# Read offline

> Download the notes as one book: EPUB for e-readers (Kindle, Xteink X4, Kobo), PDF for a computer or for print.

The book has every page of this site except the note template. Links between notes work inside the book. External links show their site name, such as "(youtube.com)", because some readers cannot open links.

## Download

| Version | EPUB | PDF |
| --- | --- | --- |
| Latest release | [formal-verification-101.epub](https://github.com/jellydn/formal-verification-101/releases/latest/download/formal-verification-101.epub) | [formal-verification-101.pdf](https://github.com/jellydn/formal-verification-101/releases/latest/download/formal-verification-101.pdf) |
| Current site (`main`) | [formal-verification-101.epub](https://jellydn.github.io/formal-verification-101/book/formal-verification-101.epub) | [formal-verification-101.pdf](https://jellydn.github.io/formal-verification-101/book/formal-verification-101.pdf) |

Each [release](https://github.com/jellydn/formal-verification-101/releases) also has a `SHA256SUMS.txt` file to check the downloads.

## Kindle

1. Download the EPUB.
2. Send it with [Send to Kindle](https://www.amazon.com/sendtokindle) (web, app, or email). The web and app take files up to 200 MB; email takes up to 50 MB.

The book has no SVG images, math, or wide tables, so Kindle can reflow it and you can change the text size.

## Xteink X4 (CrossPoint or CrossInk firmware)

Copy the EPUB to the SD card, or upload it in **File Transfer** mode. Use EPUB, not PDF: the firmware does not open PDF.

To get each new version over Wi-Fi, add this OPDS catalog in **Settings → Connectivity → OPDS Servers**:

```text
https://jellydn.github.io/formal-verification-101/opds.xml
```

Then open **OPDS Browser** and download the book.

## Build it yourself

You need Python 3.9 or later, [pandoc](https://pandoc.org), and [Typst](https://typst.app). [EPUBCheck](https://github.com/w3c/epubcheck) is optional.

```sh
./scripts/build-book.sh     # writes dist/formal-verification-101.epub and .pdf
```
