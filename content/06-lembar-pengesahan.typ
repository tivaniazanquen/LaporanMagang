// ============================================================
// AUTO — Lembar pengesahan. Nama & NIP diambil dari data.yaml.
// ============================================================

#import "../template/lib.typ": *

#let lembar-pengesahan(data) = {
  headz[LEMBAR PENGESAHAN]
  v(0.8cm)
  set par(first-line-indent: 0pt, justify: false)

  align(center)[
    #text(size: 12pt, weight: "bold")[#data.tipe]
    #v(0.5cm)
    #text(size: 12pt, weight: "bold")[#data.judul]
    #v(0.7cm)
    Oleh:
    #v(0.3cm)
    #grid(
      columns: (1fr, 1fr),
      align: (center, center),
      [
        #data.mahasiswa1.nama \
        #data.mahasiswa1.nrp
      ],
      [
        #data.mahasiswa2.nama \
        #data.mahasiswa2.nrp
      ],
    )
  ]

  v(0.9cm)
  [Disetujui oleh Pembimbing Magang:]
  v(0.5cm)

  // Tanda tangan pembimbing lapangan: tampil di bawah "(Pembimbing Lapangan)"
  // pada kolom kanan. Pita putih kosong di bagian bawah gambar dipangkas
  // (clip) agar hemat ruang vertikal.
  let ttd-lapangan = box(
    height: 0.9cm,
    clip: true,
    image("../assets/brand/ttd-pembimbing-lapangan.jpg", width: 2.46cm),
  )

  let ttd-penguji = box(
    height: 0.9cm,
    clip: true,
    image("../assets/brand/ttd-penguji.jpg", width: 1.76cm),
  )

  let tanda-tangan = (
    (data.pembimbing-departemen, "Pembimbing Departemen", ttd-penguji),
    (data.pembimbing-lapangan, "Pembimbing Lapangan", ttd-lapangan),
  )

  for (i, (orang, jabatan, ttd)) in tanda-tangan.enumerate() {
    set text(size: 11pt)
    grid(
      columns: (0.7cm, 1fr, 3.3cm),
      align: (left, left, left),
      [#(i + 1).],
      [#orang.nama \ NIP. #orang.nip],
      if ttd == none {
        [(#jabatan)]
      } else {
        // Jabatan di atas, tanda tangan di bawahnya (tengah teks jabatan).
        stack(
          dir: ttb,
          spacing: 0.15cm,
          [(#jabatan)],
          pad(left: 0.22cm, ttd),
        )
      },
    )
    v(0.55cm)
  }
}
