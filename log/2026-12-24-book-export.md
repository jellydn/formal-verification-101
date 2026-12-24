# 2026-12-24: The notes as an EPUB and a PDF

## What I did

- Built one EPUB (for a Kindle and a Xteink X4) and one PDF from the same Markdown files as the site, in the site nav order. The tools are pandoc 3.15 and Typst 0.15.1. EPUBCheck 5.4.0 checks the EPUB.
- Compared other ways to export: mkdocs-exporter (PDF only, needs Chromium), mkdocs-with-pdf (no release since 2021), and Calibre (a large install). Pandoc does not depend on MkDocs, so it still works if the site moves away from Material for MkDocs.
- Made the book fit a 480x800 screen: code blocks wrap, tables with more than 3 columns become lists, and each external link shows its site name, such as "(youtube.com)". README badges stay out of the book, because they are remote SVG images.
- CI builds the book on each pull request. A `v*` tag makes a GitHub release with the EPUB, the PDF, and `SHA256SUMS.txt`. The site serves the files of the latest release and an OPDS catalog for readers that download over Wi-Fi. The site files and the release files are the same, so `SHA256SUMS.txt` checks both.

## Test results

| Check | Result |
| --- | --- |
| EPUBCheck 5.4.0 | No errors or warnings. Every link between notes has a target. |
| Pages at 480x800, in a browser with the book CSS | Code wraps, the comparison is one list per tool, and the trace table fits. This is a simulation, not the device. |
| Send to Kindle rules | The book has no SVG, audio, video, or math. The only image is the PNG cover. It is about 85 KB, far below the 50 MB email limit. |
| Kindle (Send to Kindle) | Not tested yet. |
| Xteink X4 Classic (CrossInk) | Not tested yet: EPUB from the SD card, and the OPDS catalog. |

## What I learned

- A stray `<module>` in a note was raw HTML. The site hid the word, and EPUBCheck refused the book. Put such text in backticks.
- `pandoc --file-scope` makes links between files work, but only for paths from the repo root. A small script rewrites each link first.
- CrossPoint stops on an HTTP redirect, and GitHub release downloads redirect. The OPDS catalog therefore points to the copy on the site.
