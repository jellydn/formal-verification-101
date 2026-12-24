// Book cover: 3:5 like the X4 screen (480x800), black on white for e-ink.
// typst compile --input version=v0.1.0 cover.typ cover.png --ppi 150
#set page(width: 4in, height: 6.667in, margin: 0.4in)
#set text(font: "Libertinus Serif", fill: black)

#v(1fr)
#text(size: 34pt, weight: "bold")[Formal\ Verification\ 101]
#v(0.3in)
#line(length: 100%, stroke: 2pt)
#v(0.2in)
#text(size: 15pt)[What I learned from each tool I tried: specs, model checking, proofs, and property tests.]
#v(2fr)
#text(size: 12pt)[Dung Duc Huynh (Kaka)]
#linebreak()
#text(size: 11pt)[#sys.inputs.at("version", default: "dev")]
