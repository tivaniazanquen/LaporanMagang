// ERD Fitur Kode Darurat pada Aplikasi Mobile (Gambar 4.9)
#import "erd.typ": gambar-erd

#let erd-kode-darurat-mobile() = gambar-erd(
  caption: [ERD Fitur Kode Darurat pada Aplikasi Mobile],
  dbml: ("/erd/kode-darurat/kode-darurat.dbml",),
  baris: (
    ("users",),
    ("panic_alerts", "notifications"),
    ("notification_logs",),
  ),
  relasi: (
    (dari: "notifications", ke: "panic_alerts", jenis: "logis",
      keluar: "kiri", masuk: "kanan", label-dari: "N", label-ke: "1"),
  ),
)
