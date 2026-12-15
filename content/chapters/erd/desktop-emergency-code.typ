// ERD Fitur Aplikasi Desktop Emergency Code (Gambar 4.7)
#import "erd.typ": gambar-erd

#let erd-desktop-emergency-code() = gambar-erd(
  caption: [ERD Fitur Aplikasi Desktop Emergency Code],
  dbml: ("/erd/kode-darurat/kode-darurat.dbml",),
  baris: (
    ("users",),
    ("panic_alerts",),
    ("notification_logs",),
  ),
  lebar: 34mm,
)
