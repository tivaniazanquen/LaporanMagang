// ============================================================
// WAJIB EDIT — Abstrak laporan (sekitar 150–250 kata) + kata kunci.
// ============================================================

#import "../template/lib.typ": *

// ISI ABSTRAK — EDIT DI SINI
// Ringkas: latar belakang, tujuan, metode, hasil, kesimpulan.
#let isi-abstrak = [
  Perkembangan teknologi informasi dalam bidang kesehatan mendorong kebutuhan akan sistem informasi yang mampu mendukung proses pelayanan kesehatan secara terintegrasi dan efisien. Hasta Khanza merupakan aplikasi yang dikembangkan untuk mendukung digitalisasi layanan rumah sakit melalui integrasi dengan Sistem Informasi Manajemen Rumah Sakit (SIMRS) Khanza. Kegiatan magang ini bertujuan untuk mengimplementasikan dan mengembangkan fitur-fitur sistem informasi pelayanan kesehatan pada Hasta Khanza guna meningkatkan kemudahan akses informasi dan mendukung proses operasional pelayanan rumah sakit. Metode pelaksanaan meliputi analisis kebutuhan, perancangan, implementasi, integrasi sistem, serta pengujian fungsional terhadap fitur yang dikembangkan. Pengembangan dilakukan pada sisi frontend menggunakan Flutter dan sisi backend menggunakan Laravel dengan memanfaatkan REST API sebagai mekanisme komunikasi antarsistem. Selain itu, dilakukan integrasi dengan basis data SIMRS Khanza untuk mendukung pertukaran data pelayanan kesehatan. Hasil kegiatan magang berupa pengembangan dan implementasi berbagai fitur, meliputi pengelolaan informasi pasien, riwayat pemeriksaan, notifikasi, konten blog, triase instalasi gawat darurat (IGD), serta fitur pendukung pelayanan kesehatan lainnya. Melalui kegiatan ini, dihasilkan pengembangan sistem yang memperluas fungsionalitas Hasta Khanza dan mendukung integrasi layanan digital dengan sistem informasi rumah sakit.
]

// KATA KUNCI — EDIT DI SINI (3–5 kata, boleh pakai _miring_)
#let kata-kunci = ([Sistem Informasi Kesehatan], [Hasta Khanza], [Integrasi Sistem], [REST API], [Pengembangan Perangkat Lunak])

// ============================================================
// Tata letak — tidak perlu diedit
// ============================================================

#let halaman-abstrak(data) = {
  // Penanda untuk DAFTAR ISI — tidak tampil di halaman
  {
    show heading: none
    heading(level: 1, outlined: true, numbering: none)[ABSTRAK]
  }

  set par(first-line-indent: 0pt, justify: false)

  align(center, text(size: 12pt, weight: "bold")[#data.judul])
  v(0.7cm)

  entry-fields(
    (
      ([Nama Mahasiswa 1], [#data.mahasiswa1.nama]),
      ([NRP 1], [#data.mahasiswa1.nrp]),
      ([Nama Mahasiswa 2], [#data.mahasiswa2.nama]),
      ([NRP 2], [#data.mahasiswa2.nrp]),
      ([Departemen], [#data.institusi.departemen]),
      ([Pembimbing Departemen], [#data.pembimbing-departemen.nama]),
      ([Pembimbing Lapangan], [#data.pembimbing-lapangan.nama]),
    ),
    col-widths: (4cm, 0.3cm, 1fr),
  )

  v(0.8cm)
  align(center, text(size: 12pt, weight: "bold")[ABSTRAK])
  v(0.5cm)

  set par(justify: true, first-line-indent: 1.25cm)
  isi-abstrak

  v(0.6cm)
  set par(first-line-indent: 0pt, justify: false)
  text(weight: "bold", style: "italic")[Kata Kunci: #kata-kunci.join(", ")]
}
