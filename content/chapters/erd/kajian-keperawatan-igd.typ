// ERD Fitur Kajian Keperawatan IGD (Gambar 4.5)
#import "erd.typ": gambar-erd

#let erd-kajian-keperawatan-igd() = gambar-erd(
  caption: [ERD Fitur Kajian Keperawatan IGD],
  dbml: ("/erd/kajian-keperawatan-igd/kajian-keperawatan-igd.dbml",),
  baris: (
    ("reg_periksa", "penilaian_awal_keperawatan_igd", "petugas"),
    ("master_masalah_keperawatan_igd", "penilaian_awal_keperawatan_igd_masalah",
      "penilaian_awal_keperawatan_ralan_rencana_igd"),
    ("master_rencana_keperawatan_igd",),
  ),
)
