// ============================================================
// WAJIB EDIT — BAB III TINJAUAN PUSTAKA
// Tambah sub-bab sesuai jumlah teori/teknologi yang dipakai.
// ============================================================

#import "../../template/lib.typ": *
= TINJAUAN PUSTAKA

== PHP
PHP (_Hypertext Preprocessor_) merupakan bahasa pemrograman skrip sisi server (_server-side scripting language_) yang bersifat _open-source_ dan dirancang khusus untuk pengembangan web dinamis @php-manual. Cara kerja PHP adalah dengan mengeksekusi kode di sisi server ketika menerima permintaan HTTP dari klien, memproses logika bisnis maupun interaksi basis data, lalu mengembalikan hasilnya dalam bentuk dokumen HTML atau format pertukaran data seperti JSON.

Dalam proyek Implementasi dan Pengembangan Sistem Informasi Pelayanan Kesehatan Terintegrasi pada Aplikasi Hasta Khanza RS Bhayangkara Hasta Brata Batu, PHP berperan sebagai bahasa pemrograman utama pada sisi _back-end_. Seluruh logika pemrosesan data medis, manajemen hak akses pengguna, serta integrasi layanan kesehatan rumah sakit dibangun di atas ekosistem bahasa ini.

== Laravel
Laravel adalah _framework_ aplikasi web berbasis PHP yang mengusung pola arsitektur _Model-View-Controller_ (MVC) dengan sintaks yang ekspresif dan terstruktur @stauffer-laravel. Laravel bekerja dengan memisahkan lapisan data (_Model_), logika kontrol dan alur permintaan (_Controller_), serta tampilan (_View_), sekaligus menyediakan fitur bawaan seperti _routing_, _middleware_ autentikasi, dan Eloquent ORM untuk mempermudah manipulasi basis data.

Pada pengembangan Aplikasi Hasta Khanza, Laravel digunakan sebagai _back-end framework_ utama untuk membangun layanan inti sistem informasi rumah sakit. Laravel mengelola autentikasi berbasis peran, memproses transaksi data pelayanan kesehatan, serta menyediakan _endpoint_ layanan yang dikonsumsi oleh aplikasi klien.

== REST API
REST API (_Representational State Transfer Application Programming Interface_) merupakan gaya arsitektur perangkat lunak yang mendefinisikan standar komunikasi antar-sistem melalui protokol HTTP @fielding-rest. REST API bekerja secara _stateless_ menggunakan metode standar HTTP—seperti `GET`, `POST`, `PUT`, dan `DELETE`—untuk melakukan operasi CRUD (_Create, Read, Update, Delete_) terhadap sumber daya (_resource_) yang umumnya direpresentasikan dalam format JSON.

Relevansi REST API pada proyek ini sangat krusial sebagai jembatan penghubung antara _back-end_ Laravel dengan berbagai aplikasi klien. Melalui REST API, aplikasi _mobile_ maupun aplikasi desktop dapat bertukar data pelayanan pasien, jadwal medis, serta notifikasi darurat secara terintegrasi dan _real-time_.

== Role-Based Access Control (RBAC)
_Role-Based Access Control_ (RBAC) adalah mekanisme pengendalian akses keamanan sistem yang mengatur hak akses pengguna terhadap sumber daya berdasarkan peran (_role_) yang melekat pada masing-masing akun di dalam organisasi @ferraiolo-rbac. Cara kerja RBAC adalah dengan mengelompokkan izin akses (_permissions_) ke dalam peran-peran tertentu, lalu menetapkan peran tersebut kepada pengguna sehingga setiap akun hanya dapat mengakses fitur dan data yang sesuai dengan wewenangnya.

Dalam pengembangan Aplikasi Hasta Khanza RS Bhayangkara Hasta Brata Batu, RBAC diterapkan pada sisi _back-end_ Laravel dan basis data untuk membatasi hak akses antar-akun pengguna, meliputi peran dokter, petugas, perawat, pengguna biasa (_user_ umum), admin, supervisor, serta peran fungsional lainnya. Penerapan RBAC memastikan kerahasiaan data rekam medis terjaga dan mencegah penyalahgunaan wewenang antar-unit layanan rumah sakit.

== Dart
Dart adalah bahasa pemrograman berorientasi objek yang dikembangkan oleh Google dan dioptimalkan untuk membangun antarmuka pengguna (_user interface_) di berbagai platform @dart-docs. Dart bekerja dengan mendukung dua mode kompilasi, yakni _Just-In-Time_ (JIT) untuk mempercepat proses pengembangan melalui fitur _hot reload_, serta _Ahead-Of-Time_ (AOT) untuk menghasilkan kode mesin _native_ yang berkinerja tinggi saat aplikasi dirilis.

Dalam proyek magang ini, Dart digunakan sebagai bahasa pemrograman inti dalam pengembangan aplikasi _mobile_ Hasta Khanza. Dart menangani pengelolaan _state_ aplikasi, pemrosesan respons JSON dari REST API, serta logika interaksi pengguna pada perangkat seluler.

== Flutter
Flutter adalah _Software Development Kit_ (SDK) pengembangan aplikasi lintas platform (_cross-platform_) berbasis bahasa Dart yang memungkinkan pembuatan aplikasi _mobile_, web, dan desktop dari satu basis kode (_single codebase_) @windmill-flutter. Cara kerja Flutter adalah dengan merender seluruh komponen antarmuka (_widget_) secara langsung menggunakan mesin grafisnya sendiri tanpa bergantung pada komponen UI bawaan sistem operasi, sehingga tampilan tetap konsisten dan responsif.

Pada proyek Aplikasi Hasta Khanza, Flutter digunakan sebagai _front-end mobile_ untuk menghadirkan layanan informasi kesehatan yang mudah diakses oleh pengguna maupun tenaga medis. Flutter memfasilitasi pembuatan antarmuka interaktif yang terhubung langsung dengan layanan _back-end_ melalui REST API.

== Tailwind CSS
Tailwind CSS adalah _framework_ CSS berkonsep _utility-first_ yang menyediakan kelas-kelas utilitas tingkat rendah untuk menyusun desain antarmuka secara langsung di dalam kode markup @tailwind-docs. Cara kerjanya adalah dengan memindai berkas proyek untuk mendeteksi kelas utilitas yang digunakan, lalu mengompilasinya menjadi berkas CSS akhir yang ringkas dan optimal.

Dalam pengembangan sisi _front-end_ proyek ini, pendekatan _utility-first_ dari Tailwind CSS diterapkan untuk mempercepat proses penataan tata letak (_layouting_), tipografi, serta menjaga konsistensi desain antarmuka web pendukung maupun integrasi gaya komponen visual pada sistem informasi rumah sakit.

== C\#
C\# (_C-Sharp_) merupakan bahasa pemrograman modern berorientasi objek yang dikembangkan oleh Microsoft di atas ekosistem .NET @csharp-docs. C\# bekerja dengan mengompilasi kode sumber menjadi _Common Intermediate Language_ (CIL) yang kemudian dieksekusi oleh _Common Language Runtime_ (CLR), sehingga memberikan performa tinggi, keamanan tipe data (_type-safety_), serta dukungan penuh untuk pengembangan aplikasi desktop Windows.

Pada proyek Aplikasi Hasta Khanza RS Bhayangkara Hasta Brata Batu, C\# dimanfaatkan untuk membangun aplikasi _front-end_ desktop sederhana yang dikhususkan bagi fitur _emergency code_ (kode darurat rumah sakit). Penggunaan aplikasi desktop berbasis C\# memungkinkan petugas di unit pelayanan maupun pos jaga untuk memicu dan menerima peringatan darurat secara cepat dan ringan langsung dari komputer operasional.

== Polling
_Polling_ (khususnya _HTTP Polling_) adalah teknik komunikasi klien-server di mana aplikasi klien secara berkala mengirimkan permintaan (_request_) ke server pada interval waktu tertentu untuk memeriksa pembaruan data terbaru @loreto-polling. Cara kerjanya dimulai ketika klien mengatur pewaktu (_timer_) untuk melakukan pemanggilan API secara berulang; server kemudian langsung merespons dengan status atau data terkini apabila terdapat perubahan yang tercatat di basis data.

Pada proyek ini, mekanisme _polling_ diimplementasikan pada aplikasi desktop C\# untuk fitur _emergency code_. Aplikasi desktop secara periodik melakukan permintaan ke _endpoint_ REST API guna memantau apakah terdapat pemicuan kode darurat baru, sehingga peringatan darurat dapat segera ditampilkan kepada petugas jaga tanpa memerlukan konfigurasi koneksi soket yang kompleks pada jaringan lokal rumah sakit.

== Firebase Cloud Messaging (FCM)
_Firebase Cloud Messaging_ (FCM) adalah layanan pengiriman pesan lintas platform (_cross-platform messaging solution_) berbasis _cloud_ yang disediakan oleh Google untuk mengirimkan notifikasi dan pesan data secara gratis dan andal ke perangkat klien @fcm-docs. FCM bekerja dengan mengandalkan server perantara milik Google yang terhubung dengan layanan pengiriman bawaan sistem operasi (seperti _Google Play Services_ pada Android dan APNs pada iOS); ketika server aplikasi mengirimkan muatan pesan beserta token registrasi unik perangkat (_device token_), FCM akan meneruskannya langsung sebagai _push notification_ meskipun aplikasi klien sedang berjalan di latar belakang (_background_) maupun dalam keadaan tertutup.

Dalam proyek Implementasi dan Pengembangan Sistem Informasi Pelayanan Kesehatan Terintegrasi pada Aplikasi Hasta Khanza RS Bhayangkara Hasta Brata Batu, FCM dimanfaatkan sebagai mekanisme pengiriman notifikasi darurat (_push notification_) ke aplikasi _mobile_ Flutter untuk fitur _emergency code_. Ketika petugas memicu kode darurat, _back-end_ Laravel mengirimkan permintaan ke API FCM sehingga peringatan darurat beserta detail lokasi dan jenis kode dapat langsung diterima secara _real-time_ di ponsel tenaga medis yang bertugas.

== MySQL
MySQL adalah sistem manajemen basis data relasional (_Relational Database Management System_ / RDBMS) bersifat _open-source_ yang menggunakan bahasa kueri terstruktur (SQL) @dubois-mysql. MySQL bekerja dengan menyimpan data dalam bentuk tabel-tabel yang saling berelasi, dilengkapi mekanisme pengindeksan, transaksi ACID, serta kontrol konkurensi untuk menjaga integritas dan kecepatan akses data.

Dalam proyek ini, MySQL digunakan sebagai RDBMS baik untuk mengakses basis data operasional rumah sakit yang sudah ada maupun untuk menyimpan skema basis data baru yang dirancang khusus guna mendukung fitur notifikasi _emergency code_ serta manajemen daftar akses pengguna beserta konfigurasi RBAC-nya.

== HeidiSQL dan DBeaver
HeidiSQL dan DBeaver merupakan perangkat lunak klien administrasi basis data (_database management tool_) berbasis antarmuka grafis (GUI) yang memudahkan pengelolaan RDBMS seperti MySQL @heidisql-docs @dbeaver-docs. Kedua alat ini bekerja sebagai klien yang terhubung ke server basis data melalui protokol jaringan atau driver JDBC untuk menelusuri skema, menjalankan kueri SQL, memantau relasi antartabel, serta melakukan pengujian kueri secara visual.

Pada proyek Aplikasi Hasta Khanza, HeidiSQL dan DBeaver dimanfaatkan untuk mengakses dan mengamati struktur basis data rumah sakit yang sudah ada (_existing database_) agar dapat dipetakan dan diintegrasikan secara selaras dengan aplikasi yang dikembangkan. Selain itu, kedua perangkat lunak ini juga digunakan untuk merancang dan memverifikasi tabel-tabel baru yang dibuat khusus untuk fitur notifikasi _emergency code_ serta daftar hak akses pengguna berbasis RBAC.

== Bruno
Bruno adalah klien API (_API client_) bersifat _open-source_ dan berorientasi _offline-first_ yang dirancang untuk membuat, mengelola, dan menguji layanan API @bruno-docs. Berbeda dengan klien API konvensional yang menyimpan koleksi di _cloud_, Bruno bekerja dengan menyimpan seluruh koleksi permintaan API langsung dalam bentuk berkas teks biasa (_markup_ `.bru`) di dalam folder lokal proyek, sehingga mudah dikontrol menggunakan sistem kontrol versi seperti Git.

Dalam pengembangan Aplikasi Hasta Khanza, Bruno digunakan secara intensif pada proses pembuatan dokumentasi dan pengujian (_testing_) seluruh _endpoint_ REST API yang dibangun menggunakan Laravel. Melalui Bruno, setiap skenario permintaan—termasuk pengujian autentikasi token, pembatasan hak akses RBAC, validasi payload, dan respons _emergency code_—dapat diverifikasi sebelum diintegrasikan ke sisi _front-end_ Flutter maupun desktop C\#.

== Git
Git adalah sistem kontrol versi terdistribusi (_Distributed Version Control System_ / DVCS) bersifat _open-source_ yang dirancang untuk melacak setiap perubahan pada berkas kode sumber selama proses pengembangan perangkat lunak @chacon-git. Git bekerja dengan menyimpan riwayat perubahan (_commit_) di dalam repositori lokal maupun repositori jarak jauh (_remote repository_), serta menyediakan mekanisme percabangan (_branching_) dan penggabungan (_merging_) agar setiap pengembang dapat mengerjakan fitur secara paralel tanpa saling menimpa kode.

Dalam proyek Implementasi dan Pengembangan Sistem Informasi Pelayanan Kesehatan Terintegrasi pada Aplikasi Hasta Khanza RS Bhayangkara Hasta Brata Batu, Git digunakan sebagai sistem _version control_ utama untuk mengelola perubahan kode sumber di seluruh komponen proyek—mulai dari _back-end_ Laravel, aplikasi _mobile_ Flutter, aplikasi desktop C\#, hingga koleksi pengujian API Bruno—sekaligus mendukung kolaborasi antar-anggota tim pengembang agar berjalan terstruktur dan terdokumentasi dengan baik.

== SIMRS Khanza (SIMKES Khanza)
SIMRS Khanza (Sistem Informasi Manajemen Rumah Sakit Khanza) atau SIMKES Khanza adalah perangkat lunak sistem informasi manajemen pelayanan kesehatan bersifat _open-source_ yang dikembangkan oleh Yayasan SIMRS Khanza Indonesia (YASKI) menggunakan bahasa pemrograman Java dan basis data MySQL @yaski-khanza @winarti-khanza. Sistem ini bekerja secara terintegrasi dengan menghubungkan seluruh unit operasional fasilitas kesehatan—seperti pendaftaran pasien, rekam medis elektronik, instalasi gawat darurat (IGD), rawat jalan, rawat inap, farmasi, laboratorium, hingga kasir—dalam satu basis data terpusat yang saling terhubung.

Dalam proyek Implementasi dan Pengembangan Sistem Informasi Pelayanan Kesehatan Terintegrasi pada Aplikasi Hasta Khanza RS Bhayangkara Hasta Brata Batu, SIMRS Khanza dijadikan sebagai referensi utama baik dari sisi alur proses bisnis rumah sakit maupun struktur basis data operasional yang telah berjalan. Berdasarkan acuan tersebut, sistem Hasta Khanza dikembangkan dengan arsitektur teknologi yang lebih modern (menggunakan Laravel, Flutter, dan REST API) agar mampu menyediakan antarmuka yang lebih ramah pengguna serta mendukung aksesibilitas melalui perangkat _mobile_.