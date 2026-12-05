// ============================================================
// BAB VII KESIMPULAN DAN SARAN
// Kesimpulan menjawab rumusan masalah dan tujuan pada Bab I;
// saran disusun dari temuan selama implementasi dan pengujian.
// ============================================================

#import "../../template/lib.typ": *
#let data = yaml("../../data.yaml")

= KESIMPULAN DAN SARAN

== Kesimpulan

Kesimpulan yang didapat setelah melaksanakan magang di #data.instansi.nama adalah
sebagai berikut:

+ Selama magang telah diimplementasikan sebelas komponen pada sistem informasi
  pelayanan kesehatan Hasta Khanza. Komponen tersebut adalah pemeriksaan pasien,
  Instalasi Gawat Darurat, tindakan rawat jalan, tindakan rawat inap, aplikasi
  _desktop_ Emergency Code, autentikasi dan halaman pengguna, kode darurat pada aplikasi
  _mobile_, notifikasi kustom dan kotak masuk, blog, laporan dan permintaan, serta
  manajemen hak akses dan pemetaan akun Khanza. Komponen-komponen ini memungkinkan
  tenaga medis mencatat pemeriksaan, triase, kajian keperawatan, dan tindakan melalui
  aplikasi _mobile_ tanpa harus berada di depan komputer SIMRS Khanza.
+ Integrasi antara aplikasi _mobile_, aplikasi web manajemen, dan aplikasi _desktop_
  diterapkan dengan menjadikan layanan REST API berbasis Laravel sebagai satu-satunya
  pintu akses ke basis data. Layanan API membaca dan menulis langsung ke tabel SIMRS
  Khanza melalui koneksi basis data tersendiri tanpa mengubah skemanya, sehingga data
  yang dicatat melalui Hasta Khanza tetap dapat digunakan oleh SIMRS Khanza. Tabel
  tambahan hanya dibuat untuk kebutuhan yang tidak tersedia pada SIMRS Khanza, seperti
  hak akses, kode darurat, notifikasi, blog, laporan, dan pemetaan akun.
+ Pembatasan akses diterapkan dengan model RBAC secara berlapis, yaitu izin pada rute,
  cakupan data pada _controller_, dan penyaringan tampilan pada aplikasi klien.
  Pemetaan akun Hasta Khanza ke dokter dan petugas SIMRS Khanza memungkinkan sistem
  menentukan pasien yang menjadi tanggung jawab setiap pengguna serta menyesuaikan
  peran pengguna secara otomatis.
+ Penyampaian informasi kepada pengguna diperluas melalui kode darurat Code Red dan Code
  Blue beserta lokasi, penanda simulasi, dan rekaman suara, notifikasi kustom dari
  admin, kotak masuk yang dapat dibaca ulang, serta artikel blog. Aplikasi _mobile_
  berjalan pada Android maupun Flutter Web.
+ Pengujian _black-box_ terhadap 63 skenario pada sebelas komponen memberikan hasil
  sesuai harapan, sehingga seluruh kebutuhan fungsional dan kriteria pengujian yang
  ditetapkan dinyatakan terpenuhi.

== Saran

Saran untuk pengembangan lebih lanjut adalah sebagai berikut:

+ Sebelum digunakan secara luas, sistem sebaiknya diuji langsung bersama dokter,
  perawat, dan petugas melalui pengujian penerimaan pengguna (_user acceptance
  testing_), kemudian disertai pelatihan singkat, agar alur aplikasi sesuai dengan
  kebiasaan kerja di setiap unit pelayanan.
+ Aplikasi _mobile_ dapat dikembangkan untuk menampilkan hasil pemeriksaan penunjang,
  seperti hasil laboratorium dan radiologi, serta ringkasan rekam medis pasien, sehingga
  tenaga medis memperoleh informasi klinis yang lebih lengkap dalam satu aplikasi.
+ Data klinis yang dicatat melalui Hasta Khanza dapat diintegrasikan dengan platform
  SATUSEHAT Kementerian Kesehatan, mengingat tabel SIMRS Khanza sudah menyediakan kolom
  untuk menyimpan pengenal data SATUSEHAT.
+ Fitur kode darurat dapat dilengkapi dengan pencatatan waktu tanggap, yaitu selang waktu
  sejak kode darurat diaktifkan hingga ditangani, beserta dasbor rekapitulasi bagi
  manajemen rumah sakit sebagai bahan evaluasi kesiapsiagaan.
+ Aplikasi _mobile_ dapat dilengkapi fitur pengingat, misalnya pengingat jadwal tindakan
  atau pemeriksaan ulang pasien rawat inap, dengan memanfaatkan notifikasi yang sudah
  tersedia.
+ Bagi pengguna umum, Hasta Khanza dapat dikembangkan dengan layanan pendaftaran
  kunjungan dan informasi antrean secara daring, sehingga manfaat sistem juga dirasakan
  langsung oleh pasien.
+ Dari sisi keamanan, sistem dapat dilengkapi dengan pencatatan aktivitas pengguna
  (_audit log_) terhadap data klinis serta autentikasi dua faktor bagi akun yang memiliki
  hak akses luas, mengingat data yang dikelola merupakan data kesehatan yang bersifat
  rahasia.
