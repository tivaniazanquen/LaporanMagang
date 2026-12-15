// ERD Fitur Tindakan Rawat Jalan (Gambar 4.6)
#import "erd.typ": gambar-erd

#let erd-tindakan-rawat-jalan() = gambar-erd(
  caption: [ERD Fitur Tindakan Rawat Jalan],
  dbml: ("/erd/tindakan-rawat-jalan/tindakan-rawat-jalan.dbml",),
  baris: (
    ("dokter", "petugas", none),
    ("rawat_jl_dr", "rawat_jl_pr", "rawat_jl_drpr"),
    ("jns_perawatan", "reg_periksa"),
  ),
  kecuali: ("reg_periksa.kd_dokter",),
)
