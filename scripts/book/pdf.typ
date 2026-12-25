// Typst rules for the PDF. build-book.sh adds this file to the pandoc header.

// Pandoc puts each table in a figure, and a figure does not break across
// pages by default. Then the rows of a long table print on top of each other
// at the bottom of the page.
#show figure.where(kind: table): set block(breakable: true)

// Justified text in narrow table cells leaves large gaps between words.
#show table.cell: set par(justify: false)
