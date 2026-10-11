#!/usr/bin/env bash
# Build from docs/*.md as PDF and/or ODT in a container.
# Usage: build/build.sh [pdf|odt|all]
set -euo pipefail

# Pinned so that every machine builds with the same versions.
image="pandoc/typst:3.14.0.0"
target="${1:-all}"
name="llm-workstation"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

case "$target" in
  pdf|odt|all) ;;
  *) echo "Usage: $0 [pdf|odt|all]" >&2; exit 2 ;;
esac

if ! docker info >/dev/null 2>&1; then
  echo "Error: Docker is not available. See build/README.md." >&2
  exit 1
fi

mkdir -p "$root/build/out"

# Run inside docs/ so that relative links and images resolve.
cd "$root/docs"
# Only numbered files are chapters; docs/README.md is the GitHub index.
chapters=([0-9][0-9]-*.md)

# Run a program from the image without network access and as the current user,
# so that the generated files do not belong to root.
run() {
  local program="$1"
  shift
  docker run --rm --network none \
    --user "$(id -u):$(id -g)" \
    --volume "$root:/data" \
    --workdir /data/docs \
    --entrypoint "$program" \
    "$image" "$@"
}

common=(
  --from=gfm
  --standalone
  --metadata-file=/data/build/metadata.yaml
  --lua-filter=/data/build/chapters.lua
  --toc
  --toc-depth=2
  --number-sections
)

build_pdf() {
  run pandoc "${common[@]}" --to=typst \
    --variable=template=/build/style.typ \
    --output="/data/build/out/$name.typ" "${chapters[@]}"
  run typst compile --root /data \
    "/data/build/out/$name.typ" "/data/build/out/$name.pdf"
  echo "Created build/out/$name.pdf"
}

build_odt() {
  run pandoc "${common[@]}" --to=odt \
    --reference-doc=/data/build/reference.odt \
    --output="/data/build/out/$name.odt" "${chapters[@]}"
  echo "Created build/out/$name.odt"
}

case "$target" in
  pdf) build_pdf ;;
  odt) build_odt ;;
  all) build_pdf; build_odt ;;
esac
