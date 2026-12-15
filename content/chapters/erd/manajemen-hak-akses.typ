// ERD Fitur Manajemen Hak Akses dan Pemetaan Akun Khanza (Gambar 4.13)
#import "erd.typ": gambar-erd

#let erd-manajemen-hak-akses() = gambar-erd(
  caption: [ERD Fitur Manajemen Hak Akses dan Pemetaan Akun Khanza],
  dbml: ("/erd/manajemen-hak-akses/manajemen-hak-akses.dbml",),
  baris: (
    ("role_user", "users", "permission_user"),
    ("roles", "akun_khanza", "permissions"),
    ("dokter", "permission_role", "petugas"),
  ),
  relasi: (
    (dari: "akun_khanza", ke: "dokter", jenis: "logis",
      keluar: "bawah", masuk: "atas", label-dari: "1", label-ke: "1"),
    (dari: "akun_khanza", ke: "petugas", jenis: "logis",
      keluar: "bawah", masuk: "atas", label-dari: "1", label-ke: "1"),
  ),
)
