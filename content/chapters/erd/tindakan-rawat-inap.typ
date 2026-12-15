// ERD Fitur Tindakan Rawat Inap (Gambar 4.14)
#import "erd.typ": gambar-erd

#let erd-tindakan-rawat-inap() = gambar-erd(
  caption: [ERD Fitur Tindakan Rawat Inap],
  dbml: ("/erd/tindakan-rawat-inap/tindakan-rawat-inap.dbml",),
  baris: (
    ("dokter", "petugas", none),
    ("rawat_inap_dr", "rawat_inap_pr", "rawat_inap_drpr"),
    ("jns_perawatan_inap", "reg_periksa"),
  ),
  kecuali: ("reg_periksa.kd_dokter",),
)
