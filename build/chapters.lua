-- SPDX-FileCopyrightText: 2026 RoyBilbao
-- SPDX-License-Identifier: GPL-2.0-or-later

-- Merge the chapter files into one document.
--   * Links between chapter files become internal links.
--   * 00-*.md becomes the abstract, 90-*.md and above stay unnumbered.
--   * Table column widths follow the cell contents.
-- A link to a missing file or heading aborts the build.

local stringify = pandoc.utils.stringify
local MAX_COLUMN = 60 -- longer cell texts wrap and do not widen a column further

local function read_file(name)
  local handle = assert(io.open(name, "r"))
  local text = handle:read("a")
  handle:close()
  return text
end

local function stem(name)
  return (name:gsub("%.md$", ""))
end

local function label(name, id)
  return "kap-" .. stem(name) .. "-" .. id
end

local function load_chapters(files)
  local chapters = {}
  for _, name in ipairs(files) do
    local chapter = { name = name, anchors = {} }
    chapter.blocks = pandoc.read(read_file(name), "gfm+implicit_figures").blocks
    chapter.blocks:walk({
      Header = function(h)
        chapter.anchors[h.identifier] = true
        if h.level == 1 and not chapter.main then
          chapter.main = h.identifier
        end
      end,
    })
    if not chapter.main then
      error("No level 1 heading in " .. name)
    end
    chapters[#chapters + 1] = chapter
    chapters[name] = chapter
  end
  return chapters
end

local function url_decode(text)
  return (text:gsub("%%(%x%x)", function(hex)
    return string.char(tonumber(hex, 16))
  end))
end

local function resolve(target, current, chapters)
  if target:match("^%a[%w+.-]*:") then
    return target -- external link
  end
  local file, anchor = url_decode(target):match("^([^#]*)#?(.*)$")
  local chapter = file == "" and current or chapters[file]
  if not chapter then
    error("Broken link in " .. current.name .. ": " .. target)
  end
  if anchor == "" then
    anchor = chapter.main
  elseif not chapter.anchors[anchor] then
    error("Unknown heading in " .. current.name .. ": " .. target)
  end
  return "#" .. label(chapter.name, anchor)
end

local function fit_columns(tbl)
  local weights = {}
  for i = 1, #tbl.colspecs do
    weights[i] = 4
  end
  local function measure(rows)
    for _, row in ipairs(rows) do
      for i, cell in ipairs(row.cells) do
        local text = stringify(cell.contents)
        local weight = math.min(utf8.len(text) or #text, MAX_COLUMN)
        for word in text:gmatch("%S+") do
          weight = math.max(weight, (utf8.len(word) or #word) + 2)
        end
        weights[i] = math.max(weights[i] or 0, weight)
      end
    end
  end
  measure(tbl.head.rows)
  for _, body in ipairs(tbl.bodies) do
    measure(body.body)
  end
  local total = 0
  for _, weight in ipairs(weights) do
    total = total + weight
  end
  local specs = {}
  for i, spec in ipairs(tbl.colspecs) do
    local align = spec[1] == "AlignDefault" and "AlignLeft" or spec[1]
    specs[i] = { align, weights[i] / total }
  end
  tbl.colspecs = specs
  return tbl
end

local function escape(text)
  return (text:gsub("[&<>\"]", {
    ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;",
  }))
end

-- The ODT writer ignores "unnumbered", so write such headings directly.
-- is-list-header suppresses the number set by the outline style.
local function odt_unnumbered(h)
  local xml = '<text:h text:style-name="Heading_20_%d" text:outline-level="%d"'
    .. ' text:is-list-header="true"><text:bookmark text:name="%s"/>%s</text:h>'
  return pandoc.RawBlock("opendocument", xml:format(
    h.level, h.level, escape(h.identifier), escape(stringify(h.content))))
end

function Pandoc(doc)
  local chapters = load_chapters(PANDOC_STATE.input_files)
  local result = pandoc.Blocks({})

  for _, chapter in ipairs(chapters) do
    local number = tonumber(chapter.name:match("^(%d+)"))
    local blocks = chapter.blocks:walk({
      Header = function(h)
        h.identifier = label(chapter.name, h.identifier)
        if number >= 90 then
          if FORMAT == "odt" then
            return odt_unnumbered(h)
          end
          h.classes:insert("unnumbered")
        end
        return h
      end,
      Link = function(link)
        link.target = resolve(link.target, chapter, chapters)
        return link
      end,
      Image = function(image)
        -- Typst resolves paths from the repository root.
        if FORMAT == "typst" and not image.src:match("^%a[%w+.-]*:") then
          image.src = "/docs/" .. image.src
        end
        return image
      end,
      Table = fit_columns,
    })
    if number == 0 then
      blocks:remove(1)
      if FORMAT == "odt" then -- the Typst layout prints this heading itself
        blocks:insert(1, pandoc.Div(
          pandoc.Para(doc.meta["abstract-title"]),
          pandoc.Attr("", {}, { ["custom-style"] = "Abstract Heading" })))
      end
      doc.meta.abstract = pandoc.MetaBlocks(blocks)
    else
      result:extend(blocks)
    end
  end

  doc.blocks = result
  return doc
end
