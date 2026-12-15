// ERD Fitur Autentikasi dan Halaman Pengguna (Gambar 4.8)
#import "erd.typ": gambar-erd

#let erd-autentikasi-pengguna() = gambar-erd(
  caption: [ERD Fitur Autentikasi dan Halaman Pengguna],
  dbml: ("/erd/autentikasi-pengguna/autentikasi-pengguna.dbml",),
  baris: (
    ("roles", "users"),
    ("role_user", "device_tokens"),
  ),
)
