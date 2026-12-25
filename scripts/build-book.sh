#!/usr/bin/env bash
# Build the notes as an EPUB (Kindle, Xteink X4) and a PDF (desktop, print).
# Needs Python 3.9+, pandoc, and typst; runs epubcheck when it is installed.
# Output: dist/formal-verification-101.{epub,pdf}
set -euo pipefail
cd "$(dirname "$0")/.."

NAME=formal-verification-101
VERSION="${BOOK_VERSION:-$(git describe --tags --always --dirty 2>/dev/null || echo dev)}"
BUILD=build/book
OUT=dist

rm -rf "$BUILD" "$OUT"
mkdir -p "$BUILD" "$OUT"

# prepare.py prints the pages in book order. pandoc reads them from $BUILD,
# so that --file-scope sees the same paths that the rewritten links use.
pages=()
python3 scripts/book/prepare.py "$BUILD" > "$BUILD/pages.txt"
while IFS= read -r page; do pages+=("$page"); done < "$BUILD/pages.txt"

typst compile --input version="$VERSION" scripts/book/cover.typ "$BUILD/cover.png" --ppi 150

common=(
  --from gfm+attributes-tex_math_dollars-tex_math_gfm
  --file-scope
  --lua-filter "$PWD/scripts/book/filters.lua"
  --syntax-highlighting=none
  --metadata title="Formal Verification 101"
  --metadata subtitle="$VERSION"
  --metadata author="Dung Duc Huynh (Kaka)"
  --metadata lang=en
  --metadata rights="MIT License"
  --metadata date="$(date -u +%Y-%m-%d)"
)

(
  cd "$BUILD"
  pandoc "${common[@]}" "${pages[@]}" \
    --to epub3 --split-level 1 --toc --toc-depth 1 \
    --css "$OLDPWD/scripts/book/epub.css" \
    --epub-cover-image cover.png \
    --output "$OLDPWD/$OUT/$NAME.epub"
  pandoc "${common[@]}" "${pages[@]}" \
    --pdf-engine typst --toc --toc-depth 1 \
    --include-in-header "$OLDPWD/scripts/book/pdf.typ" \
    --variable papersize=a5 --variable margin.x=1.6cm --variable margin.y=1.8cm \
    --variable fontsize=10pt \
    --output "$OLDPWD/$OUT/$NAME.pdf"
)

if command -v epubcheck >/dev/null; then
  epubcheck --quiet "$OUT/$NAME.epub"
fi

# OPDS 1.2 catalog for readers that browse a library over Wi-Fi (CrossPoint,
# CrossInk, KOReader). The site serves it next to the book files, because
# CrossPoint stops on a redirect, such as a GitHub release download.
SITE_URL="$(sed -n 's#^site_url: *\(.*\)/$#\1#p' mkdocs.yml)"
UPDATED="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
# A tag can hold "&" or "<", which are not valid as XML text.
VERSION_XML="$(python3 -c 'import sys, html; print(html.escape(sys.argv[1]))' "$VERSION")"
cat > "$OUT/opds.xml" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<feed xmlns="http://www.w3.org/2005/Atom" xmlns:dc="http://purl.org/dc/terms/">
  <id>$SITE_URL/opds.xml</id>
  <title>Formal Verification 101</title>
  <updated>$UPDATED</updated>
  <author><name>Dung Duc Huynh (Kaka)</name></author>
  <link rel="self" href="$SITE_URL/opds.xml" type="application/atom+xml;profile=opds-catalog;kind=acquisition"/>
  <link rel="start" href="$SITE_URL/opds.xml" type="application/atom+xml;profile=opds-catalog;kind=acquisition"/>
  <entry>
    <id>urn:formal-verification-101</id>
    <title>Formal Verification 101 ($VERSION_XML)</title>
    <author><name>Dung Duc Huynh (Kaka)</name></author>
    <updated>$UPDATED</updated>
    <dc:language>en</dc:language>
    <summary>What I learned from each formal verification tool I tried.</summary>
    <link rel="http://opds-spec.org/acquisition" href="$SITE_URL/book/$NAME.epub" type="application/epub+zip"/>
  </entry>
</feed>
EOF
python3 -c 'import sys, xml.dom.minidom; xml.dom.minidom.parse(sys.argv[1])' "$OUT/opds.xml"

ls -l "$OUT"
