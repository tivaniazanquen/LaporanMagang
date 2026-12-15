// ERD Fitur Laporan dan Permintaan (Gambar 4.12)
#import "erd.typ": gambar-erd

#let erd-laporan-permintaan() = gambar-erd(
  caption: [ERD Fitur Laporan dan Permintaan],
  dbml: ("/erd/laporan-permintaan/laporan-permintaan.dbml",),
  baris: (
    ("users",),
    ("report_requests",),
  ),
  lebar: 36mm,
)
