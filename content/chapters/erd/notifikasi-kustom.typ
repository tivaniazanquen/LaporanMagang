// ERD Fitur Notifikasi Kustom dan Kotak Masuk (Gambar 4.10)
#import "erd.typ": gambar-erd

#let erd-notifikasi-kustom() = gambar-erd(
  caption: [ERD Fitur Notifikasi Kustom dan Kotak Masuk],
  dbml: ("/erd/notifikasi-kustom/notifikasi-kustom.dbml",),
  baris: (
    ("device_tokens",),
    ("custom_notifications", "users", "panic_alerts"),
    ("notifications",),
  ),
  relasi: (
    (dari: "notifications", ke: "custom_notifications", jenis: "logis",
      keluar: "atas", masuk: "bawah", label-dari: "N", label-ke: "1"),
    (dari: "notifications", ke: "panic_alerts", jenis: "logis",
      keluar: "atas", masuk: "bawah", label-dari: "N", label-ke: "1"),
  ),
)
