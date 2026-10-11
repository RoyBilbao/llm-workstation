// SPDX-FileCopyrightText: 2026 RoyBilbao
// SPDX-License-Identifier: GPL-2.0-or-later

// PDF layout. Pandoc's Typst template imports and calls `conf`.
// All fonts used here are embedded in Typst.
#let conf(
  title: none,
  subtitle: none,
  abstract: none,
  abstract-title: [Abstract],
  lang: "de",
  region: "DE",
  ..args, // further pandoc options are not needed here
  doc,
) = {
  set document(title: title)
  set page(paper: "a4", margin: 2.5cm, numbering: "1")
  set text(font: "Libertinus Serif", size: 11pt, lang: lang, region: region)
  set par(justify: true, leading: 0.7em, spacing: 1.1em)

  set heading(numbering: "1.1")
  show heading: set block(above: 1.6em, below: 0.9em)
  show heading: set par(justify: false)
  show heading.where(level: 1): set text(size: 20pt)
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    it
  }
  show heading.where(level: 2): set text(size: 14pt)
  show heading.where(level: 3): set text(size: 12pt)

  show outline.entry.where(level: 1): set block(above: 1em)
  show outline.entry.where(level: 1): set text(weight: "bold")
  show link: set text(fill: rgb("#1a4f8b"))
  show raw: set text(font: "DejaVu Sans Mono", size: 8.5pt)
  show raw.where(block: true): block.with(
    width: 100%,
    inset: 10pt,
    radius: 3pt,
    fill: luma(245),
  )

  show figure.where(kind: table): set block(breakable: true)
  show table: set text(size: 9pt)
  show table: set par(justify: false)
  show table.cell.where(y: 0): set text(weight: "bold")

  page(numbering: none)[
    #set par(justify: false)
    #set align(center)
    #v(1fr)
    #text(size: 26pt, weight: "bold", title)
    #if subtitle != none {
      v(1em)
      text(size: 14pt, subtitle)
    }
    #v(2fr)
  ]

  if abstract != none {
    heading(level: 1, numbering: none, outlined: false, abstract-title)
    abstract
  }

  doc
}
