// ERD Tabel Inti dan Registrasi SIMRS Khanza (Gambar 4.2)
#import "erd.typ": gambar-erd

#let erd-identitas-registrasi() = gambar-erd(
  caption: [ERD Tabel Inti dan Registrasi SIMRS Khanza],
  dbml: ("/erd/identitas-registrasi/identitas-registrasi.dbml",),
  baris: (
    ("reg_periksa",),
    ("pasien", "penjab", "dokter"),
    ("pegawai", "petugas", "jabatan"),
  ),
)
