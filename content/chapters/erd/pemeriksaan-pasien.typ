// ERD Fitur Pemeriksaan Pasien (Gambar 4.3)
#import "erd.typ": gambar-erd

#let erd-pemeriksaan-pasien() = gambar-erd(
  caption: [ERD Fitur Pemeriksaan Pasien],
  dbml: ("/erd/pemeriksaan-pasien/pemeriksaan-pasien.dbml",),
  baris: (
    ("pasien", "dokter", "penjab"),
    ("reg_periksa", "pegawai"),
    ("pemeriksaan_ralan", "pemeriksaan_ranap"),
  ),
  kecuali: ("pasien.kd_pj",),
)
