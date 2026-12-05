// ============================================================
// WAJIB EDIT — BAB I PENDAHULUAN
// ============================================================

#import "../../template/lib.typ": *
#let data = yaml("../../data.yaml")

= PENDAHULUAN

== Latar Belakang

Perkembangan teknologi informasi telah memberikan pengaruh yang signifikan terhadap berbagai sektor, salah satunya adalah sektor kesehatan. Pemanfaatan teknologi informasi dalam bidang kesehatan menjadi salah satu upaya untuk meningkatkan kualitas pelayanan, efisiensi operasional, serta kemudahan akses terhadap informasi. Rumah sakit sebagai institusi pelayanan kesehatan membutuhkan dukungan sistem informasi yang mampu mengelola berbagai proses operasional, mulai dari pengelolaan data pasien, pelayanan medis, hingga penyampaian informasi kepada pasien secara efektif dan terintegrasi.

Dalam pelaksanaannya, proses pelayanan kesehatan melibatkan berbagai unit dan jenis informasi yang saling berkaitan. Pengelolaan informasi yang belum terintegrasi dapat menimbulkan kendala dalam pertukaran data, aksesibilitas informasi, serta koordinasi antarbagian. Oleh karena itu, pengembangan sistem informasi yang terintegrasi menjadi salah satu kebutuhan penting dalam mendukung transformasi digital di lingkungan rumah sakit. Sistem tersebut tidak hanya perlu menyediakan layanan bagi pengguna, tetapi juga mendukung pengelolaan data dan administrasi melalui mekanisme yang terstruktur.

Hasta Khanza merupakan sistem informasi yang dikembangkan untuk mendukung digitalisasi pelayanan kesehatan melalui pemanfaatan teknologi berbasis web dan mobile serta integrasi dengan Sistem Informasi Manajemen Rumah Sakit (SIMRS) Khanza. Pengembangan sistem ini mencakup beberapa komponen, yaitu aplikasi mobile sebagai sarana akses layanan bagi pengguna, aplikasi web untuk mendukung pengelolaan dan administrasi sistem, serta backend sebagai penghubung antara antarmuka aplikasi dan basis data. Integrasi antarkomponen tersebut diperlukan agar pertukaran informasi dapat berlangsung secara konsisten dan mendukung berbagai kebutuhan pelayanan kesehatan.

Berdasarkan kebutuhan tersebut, pengembangan Hasta Khanza memerlukan implementasi dan penyempurnaan fitur secara berkelanjutan, baik pada sisi frontend maupun backend. Pengembangan juga mencakup integrasi Application Programming Interface (API) dengan sistem informasi rumah sakit untuk mendukung pengelolaan dan pertukaran data. Beberapa fitur yang dikembangkan meliputi pengelolaan informasi pasien, riwayat pemeriksaan, notifikasi, konten informasi kesehatan, triase Instalasi Gawat Darurat (IGD), serta fitur administrasi dan pendukung operasional lainnya.

Melalui kegiatan magang ini, dilakukan implementasi dan pengembangan berbagai fitur pada sistem informasi pelayanan kesehatan Hasta Khanza. Kegiatan tersebut melibatkan pengembangan antarmuka aplikasi menggunakan Flutter dan Laravel, pengembangan layanan backend menggunakan Laravel, serta integrasi data melalui REST API dengan SIMRS Khanza. Dengan demikian, kegiatan magang ini diharapkan dapat berkontribusi terhadap pengembangan sistem informasi pelayanan kesehatan yang lebih terintegrasi dan mendukung kebutuhan operasional rumah sakit.

== Tujuan

Tujuan magang ini adalah menyelesaikan kewajiban mata kuliah Magang
(#data.kode-mk) sebesar #data.sks sks dan secara khusus, tujuan kegiatan magang ini adalah sebagai berikut:
+ Mengimplementasikan dan mengembangkan fitur-fitur pada sistem informasi pelayanan kesehatan Hasta Khanza sesuai dengan kebutuhan sistem.
+ Mengembangkan antarmuka aplikasi berbasis mobile dan web untuk mendukung kebutuhan pengguna dan administrasi sistem.
+ Mengembangkan dan mengintegrasikan layanan backend melalui REST API untuk mendukung komunikasi antarkomponen sistem.
+ Mengintegrasikan sistem dengan basis data SIMRS Khanza guna mendukung pertukaran dan pengelolaan data pelayanan kesehatan.
+ Menerapkan proses pengembangan perangkat lunak, mulai dari analisis kebutuhan, implementasi, integrasi, hingga pengujian fungsional.

== Manfaat

Pelaksanaan kegiatan magang ini diharapkan dapat memberikan manfaat bagi beberapa pihak sebagai berikut.
Bagi Mahasiswa:
+ Memperoleh pengalaman praktis dalam pengembangan sistem informasi, khususnya pada bidang pelayanan kesehatan.
+ Meningkatkan kemampuan teknis dalam pengembangan aplikasi berbasis mobile dan web, pengembangan backend, serta integrasi REST API.
+ Mengimplementasikan pengetahuan yang diperoleh selama perkuliahan ke dalam penyelesaian permasalahan di lingkungan kerja profesional.
+ Mengembangkan kemampuan bekerja dalam tim, berkomunikasi, mengelola tugas, dan beradaptasi dengan alur kerja pengembangan perangkat lunak.

Bagi Instansi:
+ Mendukung pengembangan dan penyempurnaan fitur pada sistem informasi pelayanan kesehatan Hasta Khanza.
+ Membantu meningkatkan fungsionalitas sistem melalui implementasi fitur dan integrasi antarkomponen aplikasi.
+ Mendukung pengelolaan serta pertukaran data antara aplikasi Hasta Khanza dengan SIMRS Khanza.

Bagi Masyarakat:
+ Mendukung tersedianya layanan informasi kesehatan yang dapat diakses secara digital.
+ Memberikan kemudahan dalam memperoleh informasi dan memanfaatkan layanan kesehatan yang disediakan melalui sistem.
+ Mendukung peningkatan kualitas pelayanan kesehatan melalui pemanfaatan teknologi informasi.

== Rumusan Masalah

Rumusan masalah dari magang ini adalah sebagai berikut:

+ Bagaimana proses implementasi dan pengembangan fitur-fitur pada sistem informasi pelayanan kesehatan Hasta Khanza untuk mendukung kebutuhan operasional rumah sakit?
+ Bagaimana penerapan integrasi antara aplikasi berbasis mobile, web, dan backend melalui REST API dengan Sistem Informasi Manajemen Rumah Sakit (SIMRS) Khanza?

== Batasan Laporan

Kegiatan magang pada pengembangan Hasta Khanza dikerjakan oleh tiga mahasiswa dalam satu tim, dengan pembagian fitur yang disepakati bersama pembimbing lapangan. Laporan magang disusun secara terpisah, yaitu satu laporan untuk dua mahasiswa, #data.mahasiswa1.nama dan #data.mahasiswa2.nama, serta satu laporan lain untuk satu mahasiswa. Oleh karena itu, batasan laporan ini adalah sebagai berikut.

+ Pembahasan pada laporan ini hanya mencakup fitur yang dikerjakan oleh kedua penulis, yaitu sebelas komponen yang diuraikan pada Bab IV dan Bab V.
+ Fitur yang dikerjakan oleh anggota tim lainnya, seperti kajian medis, pemberian resep obat, penanganan dan pembatalan status kode darurat, serta formulir laporan dan permintaan pada aplikasi _mobile_, tidak dibahas secara rinci. Fitur tersebut hanya disebutkan apabila berkaitan langsung dengan komponen yang dibahas, dan uraian lengkapnya terdapat pada laporan magang anggota tim tersebut.
+ Fitur yang sudah tersedia sebelum magang atau dikembangkan oleh pengembang utama Hasta Khanza, seperti pengiriman _push notification_ melalui Firebase Cloud Messaging, banner beranda, dan pengubahan profil, tidak termasuk dalam pembahasan.
+ Dengan pembagian tersebut, uraian aplikasi Hasta Khanza pada laporan ini tidak mencakup seluruh fitur yang ada. Gambaran sistem secara utuh diperoleh dengan membaca laporan ini bersama laporan magang anggota tim lainnya.

== Lokasi dan Waktu Magang

Magang dilaksanakan di #data.instansi.nama, berlokasi di
#data.instansi.alamat.

Pelaksanaan dimulai pada tanggal #data.periode.mulai hingga #data.periode.selesai.

== Metodologi Magang

Metodologi dalam pembuatan laporan magang meliputi:

=== Perumusan Masalah

Tahap perumusan masalah dilakukan melalui identifikasi kebutuhan pengembangan sistem informasi pelayanan kesehatan Hasta Khanza. Proses ini diawali dengan mempelajari sistem yang telah berjalan, memahami fungsionalitas masing-masing komponen aplikasi, serta mengidentifikasi kebutuhan pengembangan fitur berdasarkan tugas yang diberikan selama pelaksanaan magang.

Identifikasi kebutuhan dilakukan melalui diskusi dan koordinasi dengan pembimbing lapangan maupun anggota tim pengembang. Selain itu, dilakukan peninjauan terhadap implementasi sistem yang sudah tersedia untuk mengetahui bagian yang memerlukan pengembangan, perbaikan, maupun penyesuaian. Hasil dari tahap ini digunakan sebagai dasar dalam menentukan ruang lingkup pekerjaan dan kebutuhan fungsional dari fitur yang akan dikembangkan.

=== Studi Literatur

Tahap studi literatur dilakukan untuk memperoleh pemahaman mengenai teknologi dan perangkat yang digunakan dalam pengembangan sistem Hasta Khanza. Studi dilakukan melalui dokumentasi resmi, referensi teknis, serta sumber pembelajaran yang relevan dengan kebutuhan pengembangan.

Beberapa teknologi yang dipelajari dan digunakan selama pelaksanaan magang meliputi:

+ *PHP*, sebagai bahasa pemrograman sisi server (_server-side_) utama untuk membangun logika bisnis dan layanan _back-end_.
+ *Laravel*, sebagai _framework_ PHP yang digunakan dalam pengembangan web manajemen dan layanan _back-end_.
+ *REST API*, sebagai mekanisme komunikasi dan pertukaran data antarkomponen sistem.
+ *Role-Based Access Control (RBAC)*, sebagai mekanisme pengaturan dan pembatasan hak akses berdasarkan peran pengguna (seperti dokter, petugas, perawat, pengguna biasa, admin, dan supervisor).
+ *Dart*, sebagai bahasa pemrograman inti dalam pengembangan logika dan pengelolaan _state_ aplikasi _mobile_.
+ *Flutter*, sebagai _framework_ pengembangan aplikasi _mobile_ lintas platform.
+ *Tailwind CSS*, sebagai _framework_ CSS berkonsep _utility-first_ untuk mendukung pengembangan antarmuka web.
+ *C\#*, sebagai bahasa pemrograman untuk membangun aplikasi _front-end_ desktop sederhana pada fitur _emergency code_.
+ *Polling*, sebagai mekanisme komunikasi berkala pada aplikasi desktop _emergency code_ untuk memantau pemicuan peringatan darurat secara real-time.
+ *Firebase Cloud Messaging (FCM)*, sebagai layanan _push notification_ berbasis _cloud_ untuk mengirimkan peringatan darurat (_emergency code_) secara _real-time_ ke aplikasi _mobile_ Flutter.
+ *MySQL*, sebagai sistem manajemen basis data relasional untuk mengakses data rumah sakit serta menyimpan konfigurasi RBAC dan notifikasi _emergency code_.
+ *HeidiSQL dan DBeaver*, sebagai perangkat lunak klien GUI untuk mengakses, mengamati struktur basis data eksisting rumah sakit, serta mengelola tabel integrasi aplikasi.
+ *Bruno*, sebagai klien API untuk membuat dokumentasi dan menguji _endpoint_ REST API sebelum diintegrasikan ke aplikasi _front-end_.
+ *Git*, sebagai sistem _version control_ untuk mengelola perubahan kode sumber dan mendukung kolaborasi tim pengembang.

Studi literatur juga mencakup pemahaman mengenai struktur proyek, pola pengembangan aplikasi, pengelolaan basis data, serta mekanisme integrasi dengan Sistem Informasi Manajemen Rumah Sakit (SIMRS) Khanza.

=== Analisis dan Perancangan Sistem

Tahap analisis dan perancangan sistem dilakukan berdasarkan kebutuhan fitur yang telah diidentifikasi sebelumnya. Analisis mencakup pemahaman alur proses bisnis, kebutuhan pengguna, struktur data, serta hubungan antara aplikasi mobile, web management, backend, dan basis data SIMRS Khanza.

Perancangan dilakukan dengan mempertimbangkan fungsionalitas sistem yang sudah berjalan agar fitur baru dapat diintegrasikan tanpa mengganggu proses yang telah tersedia. Pada sisi frontend, perancangan mencakup struktur halaman, komponen antarmuka, serta alur interaksi pengguna. Sementara itu, pada sisi backend, perancangan mencakup kebutuhan endpoint API, mekanisme validasi, pengelolaan data, serta hubungan antara aplikasi dan basis data.

=== Implementasi Sistem

Tahap implementasi merupakan proses penerjemahan hasil analisis dan perancangan ke dalam bentuk kode program. Pengembangan dilakukan pada beberapa komponen Hasta Khanza, yaitu aplikasi mobile, web management, dan layanan backend.

Implementasi aplikasi mobile dilakukan menggunakan Flutter dengan mengembangkan antarmuka dan fungsionalitas yang mendukung kebutuhan pengguna. Pengembangan web management dilakukan menggunakan Laravel untuk menyediakan fitur pengelolaan dan administrasi sistem. Sementara itu, pengembangan backend dilakukan menggunakan Laravel melalui implementasi REST API yang berfungsi sebagai penghubung antara aplikasi dengan basis data.

Pekerjaan pengembangan mencakup implementasi berbagai fitur, seperti pengelolaan informasi pasien, riwayat pemeriksaan, notifikasi, konten blog, triase Instalasi Gawat Darurat (IGD), serta fitur pendukung pelayanan kesehatan lainnya. Selain itu, dilakukan integrasi dengan basis data SIMRS Khanza untuk mendukung kebutuhan pertukaran dan pengelolaan data.

Selama proses implementasi, pengelolaan kode sumber dilakukan menggunakan Git untuk mendukung kolaborasi, pencatatan perubahan, serta pengelolaan branch dalam proses pengembangan sistem.

=== Pengujian dan Evaluasi

Tahap pengujian dan evaluasi dilakukan untuk memastikan bahwa fitur yang telah dikembangkan dapat berjalan sesuai dengan kebutuhan dan fungsionalitas yang telah ditentukan. Pengujian dilakukan terhadap fitur aplikasi, proses komunikasi antara frontend dan backend, serta integrasi data melalui REST API.

Pengujian fungsional dilakukan dengan menjalankan berbagai skenario penggunaan untuk memverifikasi kesesuaian antara masukan, proses yang dilakukan sistem, dan keluaran yang dihasilkan. Selain itu, dilakukan pemeriksaan terhadap respons API, validasi data, serta kesesuaian informasi yang ditampilkan pada aplikasi dengan data yang diperoleh dari backend.

Hasil pengujian kemudian dievaluasi untuk mengidentifikasi kesalahan atau ketidaksesuaian yang ditemukan. Apabila terdapat kendala, dilakukan perbaikan dan pengujian ulang hingga fitur dapat berjalan sesuai dengan kebutuhan yang ditetapkan.

=== Kesimpulan dan Saran

Tahap kesimpulan dan saran merupakan tahap akhir dalam pelaksanaan magang dan penyusunan laporan. Kesimpulan disusun berdasarkan keseluruhan proses pengembangan yang telah dilakukan, mulai dari identifikasi kebutuhan hingga implementasi dan pengujian sistem.

Pada tahap ini, dilakukan peninjauan terhadap hasil pekerjaan untuk mengetahui sejauh mana tujuan magang telah tercapai serta kontribusi pengembangan terhadap sistem informasi pelayanan kesehatan Hasta Khanza. Selanjutnya, saran disusun berdasarkan hasil evaluasi dan kendala yang ditemukan selama pelaksanaan magang sebagai bahan pertimbangan untuk pengembangan dan penyempurnaan sistem pada masa mendatang.

== Sistematika Laporan

=== Bab I Pendahuluan

Bab ini berisi latar belakang, tujuan, manfaat, rumusan masalah, lokasi dan waktu
magang, metodologi, serta sistematika laporan.

=== Bab II Profil Perusahaan

Bab ini berisi gambaran umum instansi/perusahaan tempat pelaksanaan magang.

=== Bab III Tinjauan Pustaka

Bab ini berisi dasar teori dari teknologi yang digunakan dalam menyelesaikan proyek
magang.

=== Bab IV Analisis dan Perancangan Sistem

Bab ini berisi analisis kebutuhan dan perancangan solusi/sistem yang dikerjakan selama
magang.

=== Bab V Implementasi Sistem

Bab ini berisi uraian tahap-tahap yang dilakukan untuk proses implementasi aplikasi.

=== Bab VI Pengujian dan Evaluasi

Bab ini berisi hasil uji coba dan evaluasi dari aplikasi yang telah dikembangkan.

=== Bab VII Kesimpulan dan Saran

Bab ini berisi kesimpulan dan saran yang didapat dari proses pelaksanaan magang.
