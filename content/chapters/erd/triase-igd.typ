// ERD Fitur Triase IGD (Gambar 4.4)
#import "erd.typ": gambar-erd

#let erd-triase-igd() = gambar-erd(
  caption: [ERD Fitur Triase IGD],
  dbml: ("/erd/triase-igd/triase-igd.dbml",),
  baris: (
    ("master_triase_macam_kasus", "data_triase_igd", "data_triase_igdprimer"),
    ("reg_periksa", "data_triase_igdsekunder", "pegawai"),
    ("master_triase_pemeriksaan",
      (
        id: "skala-master",
        anggota: ("master_triase_skala1", "master_triase_skala2", "master_triase_skala3",
          "master_triase_skala4", "master_triase_skala5"),
        judul: "master_triase_|skala1–5",
        kolom: (
          (tag: "PK", nama: "kode_skala1–5"),
          (tag: "FK", nama: "kode_pemeriksaan"),
        ),
      ),
      (
        id: "skala-detail",
        anggota: ("data_triase_igddetail_skala1", "data_triase_igddetail_skala2",
          "data_triase_igddetail_skala3", "data_triase_igddetail_skala4",
          "data_triase_igddetail_skala5"),
        judul: "data_triase_|igddetail_skala1–5",
        kolom: (
          (tag: "PK·FK", nama: "no_rawat"),
          (tag: "PK·FK", nama: "kode_skala1–5"),
        ),
      )),
  ),
)
