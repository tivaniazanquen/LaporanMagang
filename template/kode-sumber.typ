// ============================================================
// AUTO â€” Figure wrapper untuk kode sumber dengan syntax highlight
// ============================================================
// Penggunaan:
//   #kode-sumber(caption: "Judul", ```python
//   def hello(): pass
//   ```)

// Kontainer abu-abu yang boleh terpotong antar halaman.
// - `breakable: true` membuat kotak mengikuti alur halaman (bukan satu kotak
//   raksasa yang meluber); aturan `show figure ... breakable` ada di template.
// - `show raw: set text(size: 8.5pt)` memadatkan kode agar sebagian besar blok
//   tidak perlu terpotong sama sekali.
#let kode-sumber(caption: "", body) = figure(
  kind: "kode",
  supplement: [Kode Sumber],
  caption: caption,
  block(
    width: 100%,
    breakable: true,
    fill: luma(248),
    stroke: 0.5pt + luma(195),
    radius: 2pt,
    inset: (x: 8pt, y: 7pt),
    above: 0.8em,
    below: 0.7em,
    align(left, {
      show raw: set text(size: 8.5pt)
      body
    }),
  ),
)
