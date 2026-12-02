// ============================================================
// WAJIB EDIT — Biodata penulis. Data dasar diambil dari data.yaml.
// Foto: simpan di assets/figures/foto-penulis.png lalu hapus komentar.
// ============================================================


#import "../template/lib.typ": *

#let biodata-satu-mahasiswa(mahasiswa, data) = {
  headz[BIODATA PENULIS]
  v(0.8cm)
  set par(first-line-indent: 0pt, justify: false)

  entry-fields(
    (
      ([Nama], [#mahasiswa.nama]),
      ([Tempat, Tanggal Lahir], [#mahasiswa.tempat-lahir, #mahasiswa.tanggal-lahir]),
      ([Jenis Kelamin], [#mahasiswa.jenis-kelamin]),
      ([Telepon], [#mahasiswa.telepon]),
      ([Email], [#mahasiswa.email]),
    ),
    col-widths: (4.3cm, 0.3cm, 1fr),
  )

  v(0.8cm)
  text(weight: "bold")[AKADEMIS]
  v(0.4cm)

  entry-fields(
    (
      ([Kuliah], [#data.institusi.departemen -- #data.institusi.nama]),
      ([Angkatan], [#mahasiswa.angkatan]),
      ([Semester], [#mahasiswa.semester]),
    ),
    col-widths: (4.3cm, 0.3cm, 1fr),
  )
}

#let biodata-penulis(data) = {
  biodata-satu-mahasiswa(data.mahasiswa1, data)
  pagebreak()
  biodata-satu-mahasiswa(data.mahasiswa2, data)
}
