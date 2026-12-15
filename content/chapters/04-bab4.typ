// ============================================================
// BAB IV ANALISIS DAN PERANCANGAN SISTEM
// Diselaraskan dengan Bab I (metodologi), Bab III (teknologi),
// dan Bab V (sebelas komponen yang diimplementasikan).
// ============================================================

#import "../../template/lib.typ": *
#import "erd/identitas-registrasi.typ": erd-identitas-registrasi
#import "erd/pemeriksaan-pasien.typ": erd-pemeriksaan-pasien
#import "erd/triase-igd.typ": erd-triase-igd
#import "erd/kajian-keperawatan-igd.typ": erd-kajian-keperawatan-igd
#import "erd/tindakan-rawat-jalan.typ": erd-tindakan-rawat-jalan
#import "erd/desktop-emergency-code.typ": erd-desktop-emergency-code
#import "erd/autentikasi-pengguna.typ": erd-autentikasi-pengguna
#import "erd/kode-darurat-mobile.typ": erd-kode-darurat-mobile
#import "erd/notifikasi-kustom.typ": erd-notifikasi-kustom
#import "erd/blog.typ": erd-blog
#import "erd/laporan-permintaan.typ": erd-laporan-permintaan
#import "erd/manajemen-hak-akses.typ": erd-manajemen-hak-akses
#import "erd/tindakan-rawat-inap.typ": erd-tindakan-rawat-inap

// Tabel: teks rata kiri, dan nama kode boleh dipotong setelah "_", ".",
// "-", atau "/" agar tidak keluar dari garis sel.
#show table: set par(justify: false)
#show table: it => {
  show raw.where(block: false): r => text(
    font: "DejaVu Sans Mono",
    size: 0.85em,
    r.text
      .replace("_", "_\u{200B}")
      .replace(".", ".\u{200B}")
      .replace("-", "-\u{200B}")
      .replace("/", "/\u{200B}"),
  )
  it
}

// Nama tabel/kolom di dalam teks juga boleh dipotong setelah "_", ".", "-",
// atau "/" agar baris tidak merenggang karena satu pengenal panjang.
#show raw.where(block: false): it => text(
  font: "DejaVu Sans Mono",
  size: 0.85em,
  it.text.replace("_", "_\u{200B}").replace(".", ".\u{200B}").replace("-", "-\u{200B}").replace("/", "/\u{200B}"),
)

= ANALISIS DAN PERANCANGAN SISTEM

Bab ini menguraikan tahap analisis dan perancangan sistem yang menjadi dasar
implementasi pada Bab V. Tahap analisis dilakukan untuk memahami sistem Hasta Khanza
yang telah berjalan, pengguna yang terlibat, serta kebutuhan fitur yang ditugaskan
selama magang. Tahap perancangan kemudian menerjemahkan kebutuhan tersebut ke dalam
arsitektur sistem, rancangan data, rancangan hak akses, serta spesifikasi perangkat
yang digunakan.

== Analisis Sistem

=== Definisi Umum Aplikasi

Hasta Khanza merupakan sistem informasi pelayanan kesehatan yang dikembangkan untuk
RS Bhayangkara Hasta Brata Batu. Sistem ini dibangun di atas basis data Sistem
Informasi Manajemen Rumah Sakit (SIMRS) Khanza yang telah digunakan rumah sakit dalam
kegiatan operasional sehari-hari @yaski-khanza. SIMRS Khanza berbentuk aplikasi
_desktop_ berbasis Java, sehingga akses terhadap data pelayanan terbatas pada komputer
yang terpasang aplikasi tersebut. Hasta Khanza hadir untuk memperluas akses tersebut
melalui aplikasi _mobile_, aplikasi web, dan aplikasi _desktop_ pendukung yang
seluruhnya terhubung ke satu layanan REST API, tanpa mengganti SIMRS Khanza yang sudah
berjalan.

Secara umum, Hasta Khanza terdiri atas empat bagian berikut.

+ *Aplikasi _mobile_* berbasis Flutter, digunakan oleh tenaga medis dan pengguna umum
  untuk mengakses layanan, mengisi formulir klinis, serta menerima notifikasi darurat.
+ *Aplikasi web manajemen* berbasis Laravel, digunakan oleh admin dan supervisor untuk
  pengelolaan data, konten, serta pengaturan hak akses pengguna.
+ *Layanan REST API* berbasis Laravel, berperan sebagai penghubung tunggal antara
  seluruh aplikasi klien dengan basis data.
+ *Aplikasi _desktop_ Emergency Code* berbasis C\#, digunakan pada komputer unit
  pelayanan dan pos jaga untuk mengirim serta menerima kode darurat RED dan BLUE.

Pengguna Hasta Khanza dibedakan berdasarkan peran (_role_), dan setiap peran memiliki
kewenangan yang berbeda terhadap fitur dan data. Pemetaan peran pengguna yang terlibat
pada pengembangan selama magang ditunjukkan pada tabel berikut.

#figure(
  caption: [Peran Pengguna Sistem Hasta Khanza],
  table(
    columns: (0.9cm, 2.8cm, 1fr),
    align: (center, left, left),
    [*No*], [*Peran*], [*Kewenangan Utama*],
    [1.], [Dokter], [Mencatat pemeriksaan pasien, mengisi formulir klinis IGD, serta
      mencatat tindakan pada pasien yang menjadi tanggung jawabnya.],
    [2.], [Perawat], [Mencatat pemeriksaan, mengisi triase dan kajian keperawatan IGD,
      serta mencatat tindakan bersama dokter.],
    [3.], [Petugas], [Mencatat tindakan pelayanan, serta mengirim dan menangani kode
      darurat.],
    [4.], [Admin], [Mengelola konten blog, notifikasi kustom, laporan dan permintaan,
      pemetaan akun Khanza, serta pengaturan hak akses melalui aplikasi web manajemen.],
    [5.], [Supervisor], [Memantau kegiatan pelayanan dan mengelola status kode darurat.],
    [6.], [Pengguna umum], [Mengakses informasi kesehatan dan layanan yang disediakan
      bagi pasien.],
  ),
)

=== Ruang Lingkup Pengembangan

Berdasarkan hasil identifikasi kebutuhan bersama pembimbing lapangan dan tim pengembang,
pekerjaan yang dibahas pada laporan ini difokuskan pada sebelas komponen. Komponen yang
dikerjakan oleh anggota tim lainnya tidak termasuk dalam ruang lingkup ini, sesuai
batasan laporan pada Bab I. Empat komponen pertama adalah
Komponen Pemeriksaan Pasien, Komponen Instalasi Gawat Darurat (IGD), Komponen Tindakan
Rawat Jalan, dan Komponen Aplikasi Desktop Emergency Code. Tujuh komponen berikutnya
adalah Komponen Autentikasi dan Halaman Pengguna, Komponen Kode Darurat pada Aplikasi
_Mobile_, Komponen Notifikasi Kustom dan Kotak Masuk, Komponen Blog, Komponen Laporan dan
Permintaan, Komponen Manajemen Hak Akses dan Pemetaan Akun Khanza, serta Komponen
Tindakan Rawat Inap.

Sebagian besar komponen dikembangkan pada aplikasi _mobile_ beserta layanan API
pendukungnya. Komponen Aplikasi Desktop Emergency Code dikembangkan sebagai aplikasi
_desktop_ terpisah yang memanfaatkan layanan API yang sama, sedangkan komponen kode
darurat, notifikasi kustom, blog, laporan, dan manajemen hak akses juga memiliki halaman
pengelolaan pada aplikasi web manajemen.

Hasil peninjauan terhadap sistem yang telah berjalan menunjukkan beberapa kondisi yang
melatarbelakangi pengembangan komponen-komponen tersebut.

+ Pencatatan pemeriksaan, triase IGD, kajian keperawatan, dan tindakan pelayanan hanya
  dapat dilakukan melalui aplikasi _desktop_ SIMRS Khanza, sehingga tenaga medis harus
  berada di depan komputer untuk mengisi data.
+ Formulir pada SIMRS Khanza tidak membatasi tampilan berdasarkan peran, sehingga
  diperlukan mekanisme RBAC yang memisahkan kewenangan dokter, perawat, dan petugas
  pada aplikasi yang baru.
+ Penyampaian kode darurat rumah sakit belum terintegrasi dengan aplikasi. Aplikasi
  _mobile_ dapat menerima kode darurat melalui _push notification_, namun komputer
  operasional di unit pelayanan memerlukan klien tersendiri yang tetap dapat menerima
  peringatan di jaringan lokal rumah sakit.
+ _Push notification_ hanya tampil sesaat dan tidak dapat dibaca ulang, sementara admin
  belum memiliki sarana untuk mengirim pemberitahuan biasa kepada pengguna atau kelompok
  peran tertentu.
+ Akun pengguna Hasta Khanza belum terhubung dengan identitas dokter dan petugas pada
  SIMRS Khanza, sehingga sistem tidak dapat menentukan data pasien yang menjadi tanggung
  jawab setiap pengguna.
+ Belum tersedia sarana terpusat untuk menyampaikan informasi kesehatan kepada pengguna
  maupun untuk mencatat pengaduan _bug_ dan permintaan fitur dari petugas.

=== Analisis Kebutuhan Fungsional

Kebutuhan fungsional menggambarkan layanan yang harus disediakan sistem pada setiap
komponen. Rincian kebutuhan fungsional ditunjukkan pada tabel berikut.

#allow-table-break[
  #figure(
    caption: [Kebutuhan Fungsional Sistem],
    table(
      columns: (0.9cm, 3cm, 1fr),
      align: (center + horizon, left + horizon, left),
      table.header(
        [*No*], [*Komponen*], [*Kebutuhan Fungsional*],
      ),
      [1.], table.cell(rowspan: 3)[Pemeriksaan Pasien],
        [Sistem dapat menampilkan daftar pasien beserta pencarian, rentang tanggal, dan
        jenis pelayanan (rawat jalan atau rawat inap).],
      [2.], [Dokter dan perawat dapat mengisi hasil pemeriksaan beserta tanda vital pada
        satu nomor rawat.],
      [3.], [Sistem dapat menampilkan riwayat pemeriksaan seluruh kunjungan pasien secara
        kronologis.],
      [4.], table.cell(rowspan: 3)[Instalasi Gawat Darurat],
        [Sistem dapat menampilkan daftar dan detail pasien IGD.],
      [5.], [Dokter dan perawat dapat mengisi triase primer maupun sekunder sesuai aturan
        skala pada SIMRS Khanza.],
      [6.], [Dokter dan perawat dapat mengisi kajian awal keperawatan IGD, termasuk
        penilaian nyeri dan risiko jatuh.],
      [7.], table.cell(rowspan: 3)[Tindakan Rawat Jalan],
        [Sistem dapat menampilkan daftar pasien rawat jalan dan master tindakan
        bertarif.],
      [8.], [Dokter dan petugas dapat mencatat tindakan dokter, tindakan petugas, maupun
        tindakan bersama.],
      [9.], [Pengguna dapat melihat riwayat tindakan serta mengubah tanggal dan jam
        tindakan yang telah dicatat.],
      [10.], table.cell(rowspan: 4)[Aplikasi Desktop Emergency Code],
        [Petugas dapat masuk ke aplikasi menggunakan akun Hasta Khanza.],
      [11.], [Petugas dapat mengirim kode darurat RED atau BLUE beserta lokasi, penanda
        simulasi, dan rekaman suara opsional.],
      [12.], [Aplikasi dapat menerima kode darurat dari pengguna lain secara berkala
        serta membunyikan alarm dan menampilkan _popup_.],
      [13.], [Pengguna berwenang dapat mengubah status kode darurat menjadi ditangani,
        nonaktif, atau dibatalkan.],
      [14.], table.cell(rowspan: 2)[Autentikasi dan Halaman Pengguna],
        [Pengguna dapat masuk ke aplikasi _mobile_ dan melihat beranda serta profil
        beserta perannya.],
      [15.], [Sistem dapat mendaftarkan token perangkat pengguna sebagai penerima
        notifikasi tanpa menimbulkan duplikasi.],
      [16.], table.cell(rowspan: 3)[Kode Darurat pada Aplikasi _Mobile_],
        [Pengguna dapat mengirim kode darurat beserta unit, koordinat GPS, penanda
        simulasi, dan rekaman suara dari aplikasi _mobile_ maupun peramban.],
      [17.], [Sistem dapat menyimpan kode darurat dan mencatat hasil pengiriman
        notifikasinya.],
      [18.], [Admin dapat memantau daftar dan detail kode darurat pada web manajemen.],
      [19.], table.cell(rowspan: 3)[Notifikasi Kustom dan Kotak Masuk],
        [Admin dapat mengirim notifikasi kepada satu pengguna atau satu peran.],
      [20.], [Pengguna dapat membaca ulang seluruh notifikasi kode darurat dan notifikasi
        kustom pada kotak masuk beserta status dibaca.],
      [21.], [Aplikasi dapat menampilkan banner notifikasi kustom yang dibedakan dari
        banner kode darurat.],
      [22.], table.cell(rowspan: 2)[Blog],
        [Admin dapat membuat, mengubah, menerbitkan, dan menghapus artikel beserta
        gambar dan media.],
      [23.], [Pengguna dapat membaca artikel yang sudah terbit pada aplikasi _mobile_.],
      [24.], table.cell(rowspan: 2)[Laporan dan Permintaan],
        [Sistem dapat menyimpan pengaduan _bug_, permintaan fitur, dan laporan lain beserta
        tangkapan layar.],
      [25.], [Admin dapat menyaring, mencatat, dan mengubah status laporan pada web
        manajemen.],
      [26.], table.cell(rowspan: 2)[Manajemen Hak Akses dan Pemetaan Akun Khanza],
        [Admin dapat mengelola pengguna, peran, dan izin.],
      [27.], [Admin dapat menghubungkan pengguna dengan dokter atau petugas SIMRS Khanza,
        dan peran pengguna disesuaikan secara otomatis.],
      [28.], table.cell(rowspan: 2)[Tindakan Rawat Inap],
        [Sistem dapat menampilkan daftar pasien rawat inap.],
      [29.], [Dokter dan petugas dapat mencatat tindakan rawat inap sesuai tab yang
        diizinkan bagi perannya.],
    ),
  )
]

=== Analisis Kebutuhan Non-fungsional

Selain kebutuhan fungsional, sistem juga harus memenuhi kebutuhan non-fungsional
berikut.

+ *Keamanan akses*, yaitu setiap permintaan ke layanan API harus terautentikasi
  menggunakan token, dan setiap operasi diperiksa izinnya berdasarkan peran pengguna di
  sisi server.
+ *Kompatibilitas data*, yaitu data yang ditulis oleh Hasta Khanza harus tetap dapat
  dibaca oleh SIMRS Khanza, sehingga struktur tabel dan aturan kolom yang sudah ada
  tidak boleh diubah.
+ *Integritas data*, yaitu penyimpanan yang melibatkan lebih dari satu tabel harus
  dijalankan dalam satu transaksi agar tidak terjadi penyimpanan sebagian.
+ *Ketersediaan peringatan darurat*, yaitu kode darurat harus tetap dapat diterima
  meskipun terjadi gangguan jaringan sesaat, dan kegagalan satu permintaan tidak boleh
  menghentikan aplikasi.
+ *Keterlacakan*, yaitu aktivitas dan galat pada aplikasi _desktop_ harus tercatat
  dalam berkas log, dan hasil setiap pengiriman notifikasi harus tercatat pada basis
  data, agar penyebab kegagalan dapat ditelusuri.
+ *Ketahanan data notifikasi*, yaitu kode darurat dan notifikasi kustom harus tersimpan
  lebih dahulu sebelum dikirim, sehingga gangguan pada layanan Firebase tidak
  menghilangkan data.
+ *Kompatibilitas platform*, yaitu aplikasi _mobile_ harus dapat berjalan pada Android
  maupun peramban (Flutter Web), termasuk perekaman suara dan pemuatan media yang
  memerlukan header CORS.
+ *Kemudahan konfigurasi*, yaitu nilai yang bergantung pada lingkungan rumah sakit,
  seperti kunci enkripsi Khanza dan kode jabatan perawat, harus dapat diubah tanpa
  merilis ulang kode.

== Perancangan Sistem

=== Desain Sistem

Sistem Hasta Khanza dirancang menggunakan arsitektur _client-server_ dengan layanan
REST API sebagai satu-satunya pintu akses ke basis data. Rancangan arsitektur sistem
ditunjukkan pada gambar berikut.

#let kotak(fill: rgb("#eef3fa"), body) = rect(
  width: 100%,
  inset: 7pt,
  radius: 3pt,
  stroke: 0.6pt + rgb("#3b5b8c"),
  fill: fill,
  align(center, text(size: 9pt, body)),
)
#let panah(label) = align(center, text(size: 8pt)[#sym.arrow.t.b \ #label])

#figure(
  block(width: 100%, breakable: false, {
    set par(justify: false, first-line-indent: 0pt)
    grid(
      columns: (1fr, 1fr, 1fr),
      column-gutter: 8pt,
      row-gutter: 6pt,
      kotak[*Aplikasi _Mobile_* \ Flutter / Dart],
      kotak[*Aplikasi Web Manajemen* \ Laravel / Tailwind CSS],
      kotak[*Aplikasi _Desktop_ Emergency Code* \ C\# / WinForms],
      grid.cell(colspan: 3, panah[HTTP/JSON + token Bearer (_polling_ pada _desktop_)]),
      grid.cell(colspan: 3, kotak(fill: rgb("#dfe9f5"))[
        *Layanan REST API — Laravel* \
        Autentikasi Sanctum #sym.dot.c _Middleware_ RBAC #sym.dot.c Validasi
        #sym.dot.c Logika bisnis
      ]),
      grid.cell(colspan: 2, panah[Kueri SQL]),
      panah[Pengiriman notifikasi],
      grid.cell(colspan: 2, kotak(fill: rgb("#f3f3f3"))[
        *Basis Data MySQL* \
        Tabel SIMRS Khanza (pasien, registrasi, pemeriksaan, triase, tindakan) \
        Tabel tambahan Hasta Khanza (RBAC, kode darurat, notifikasi, blog, laporan,
        pemetaan akun)
      ]),
      kotak(fill: rgb("#f3f3f3"))[*Firebase Cloud Messaging* \ _push notification_
        ke aplikasi _mobile_],
      grid.cell(colspan: 2, panah[Dibaca bersama]),
      [],
      grid.cell(colspan: 2, kotak(fill: rgb("#f3f3f3"))[
        *Aplikasi _Desktop_ SIMRS Khanza* (Java, sudah berjalan)
      ]),
      [],
    )
  }),
  caption: [Arsitektur Sistem Hasta Khanza],
)

Lapisan klien terdiri atas aplikasi _mobile_, aplikasi web manajemen, dan aplikasi
_desktop_ Emergency Code. Ketiganya hanya bertanggung jawab atas tampilan, penerimaan
masukan, validasi awal, dan penyusunan permintaan. Tidak ada aplikasi klien yang
terhubung langsung ke basis data, sehingga seluruh aturan bisnis dan pemeriksaan hak
akses terpusat pada layanan API. Aplikasi web manajemen pun tidak menyimpan data
operasional sendiri; seluruh halamannya memanggil layanan API dengan token admin yang
tersimpan pada sesi, dan berkas seperti gambar artikel maupun tangkapan layar laporan
diunggah ke layanan API lalu hanya alamatnya yang diteruskan.

Lapisan layanan dibangun menggunakan Laravel @stauffer-laravel. Setiap permintaan
melewati tiga tahap pemeriksaan, yaitu autentikasi token menggunakan Laravel Sanctum,
otorisasi melalui _middleware_ izin dan peran, lalu validasi masukan pada kelas
permintaan. Setelah lolos pemeriksaan, _controller_ menjalankan logika bisnis dan
membaca atau menulis data pada basis data. Untuk fitur kode darurat dan notifikasi
kustom, layanan API juga meneruskan pesan ke Firebase Cloud Messaging agar diterima oleh
aplikasi _mobile_ sebagai _push notification_ @fcm-docs, sekaligus menyimpan salinannya
pada kotak masuk setiap penerima.

Lapisan data menggunakan MySQL @dubois-mysql. Layanan API membaca dan menulis langsung
ke tabel SIMRS Khanza yang telah ada, sehingga data yang dicatat melalui Hasta Khanza
juga langsung terlihat pada aplikasi _desktop_ SIMRS Khanza, dan sebaliknya. Tabel
tambahan hanya dibuat untuk kebutuhan yang tidak tersedia pada SIMRS Khanza, yaitu
pengaturan hak akses berbasis peran, pencatatan kode darurat, notifikasi, blog, laporan,
dan pemetaan akun. Kedua kelompok tabel diakses melalui dua koneksi basis data yang
terpisah pada layanan API, yaitu koneksi utama untuk tabel tambahan dan koneksi `khanza`
untuk tabel SIMRS Khanza.

Alur komunikasi pada sistem berlangsung sebagai berikut.

+ Pengguna masuk ke aplikasi klien dan memperoleh token autentikasi dari layanan API.
+ Setiap tindakan pengguna dikirim sebagai permintaan HTTP ke _endpoint_ REST API dengan
  menyertakan token pada header `Authorization`.
+ Layanan API memeriksa token, izin, dan masukan, lalu menjalankan kueri ke basis data.
+ Hasil pemrosesan dikembalikan dalam format JSON untuk ditampilkan oleh aplikasi
  klien. Apabila izin tidak mencukupi, layanan API membalas kode status `403`.

Aplikasi _desktop_ Emergency Code menggunakan pola komunikasi yang sedikit berbeda.
Karena tidak memakai Firebase Cloud Messaging, aplikasi ini mengirim permintaan ke
_endpoint_ kode darurat secara berkala (_polling_) untuk memeriksa apakah terdapat kode
darurat baru atau perubahan status @loreto-polling. Pendekatan ini dipilih agar
aplikasi tetap dapat bekerja pada jaringan lokal rumah sakit tanpa konfigurasi _push
notification_ pada komputer operasional.

=== Perancangan Basis Data

Perancangan basis data mengikuti prinsip tidak mengubah skema SIMRS Khanza yang sudah
berjalan. Oleh karena itu, setiap komponen dipetakan lebih dahulu ke tabel Khanza yang
digunakan oleh form _desktop_ yang setara, kemudian aturan kolom seperti kunci utama,
kolom NOT NULL, dan nilai enum diikuti pada validasi layanan API. Pemetaan tabel yang
digunakan setiap komponen ditunjukkan pada tabel berikut.

#allow-table-break[#figure(
  caption: [Pemetaan Komponen terhadap Tabel Basis Data],
  table(
    columns: (0.9cm, 3cm, 1fr),
    align: (center, left, left),
    table.header([*No*], [*Komponen*], [*Tabel yang Digunakan*]),
    [1.], [Pemeriksaan Pasien], [`reg_periksa`, `pasien`, `dokter`, `penjab`,
      `pemeriksaan_ralan`, `pemeriksaan_ranap`],
    [2.], [Instalasi Gawat Darurat], [`data_triase_igd`, `data_triase_igdprimer`,
      `data_triase_igdsekunder`, tabel detail skala triase,
      `penilaian_awal_keperawatan_igd` beserta tabel masalah dan rencana],
    [3.], [Tindakan Rawat Jalan], [`reg_periksa`, `jns_perawatan`, tabel tindakan dokter,
      tindakan petugas, dan tindakan dokter-petugas rawat jalan],
    [4.], [Aplikasi Desktop Emergency Code], [Tabel tambahan kode darurat beserta
      berkas rekaman suara],
    [5.], [Autentikasi dan Halaman Pengguna], [`users`, `device_tokens`],
    [6.], [Kode Darurat pada Aplikasi _Mobile_], [`panic_alerts` (dengan kolom
      `gps_coordinates`, `audio_path`, dan `is_simulation`), `notification_logs`],
    [7.], [Notifikasi Kustom dan Kotak Masuk], [`custom_notifications`, `notifications`,
      `device_tokens`],
    [8.], [Blog], [`blogs`],
    [9.], [Laporan dan Permintaan], [`report_requests`],
    [10.], [Manajemen Hak Akses dan Pemetaan Akun Khanza], [`users`, `roles`,
      `permissions` beserta tabel relasinya, `akun_khanza`, serta `dokter` dan `petugas`
      pada SIMRS Khanza],
    [11.], [Tindakan Rawat Inap], [`reg_periksa`, `jns_perawatan_inap`, `rawat_inap_dr`,
      `rawat_inap_pr`, `rawat_inap_drpr`],
  ),
)]

Struktur tabel SIMRS Khanza diamati menggunakan HeidiSQL dan DBeaver untuk mengetahui
relasi antartabel serta kolom yang wajib diisi @heidisql-docs @dbeaver-docs. Hasil
pengamatan ini menjadi dasar beberapa keputusan perancangan, misalnya penentuan tabel
tujuan pemeriksaan berdasarkan kolom `status_lanjut`, pengisian nilai awal untuk kolom
NOT NULL, serta urutan penghapusan tabel detail triase yang kunci asingnya mengarah ke
`reg_periksa`.

Tabel tambahan dirancang dengan kunci utama UUID. Tabel `notifications` menyimpan satu
baris per penerima dengan kolom `source_type` yang membedakan asal notifikasi, yaitu
`code_red`, `code_blue`, atau `custom`, sehingga kode darurat dan notifikasi kustom dapat
ditampilkan dalam satu kotak masuk. Tabel `akun_khanza` menyimpan pengenal Khanza milik
setiap pengguna dalam bentuk terenkripsi AES, mengikuti cara SIMRS Khanza menyimpan
pengenal pada tabel `user` miliknya.

Relasi antartabel SIMRS Khanza mengikuti kunci asing yang sudah ada pada basis data
rumah sakit, sedangkan tabel tambahan Hasta Khanza memakai kunci asing dengan aturan
_cascade on delete_. Rancangan basis data setiap fitur ditunjukkan dalam bentuk ERD pada
gambar-gambar berikut. Setiap kotak mewakili satu tabel: judul berlatar biru menandai
tabel SIMRS Khanza dan judul berlatar hijau menandai tabel tambahan Hasta Khanza. Baris
di dalam kotak memuat kolom kunci beserta penandanya, yaitu PK untuk kunci utama, FK
untuk kunci asing, dan UQ untuk kolom unik. Garis penuh menyatakan kunci asing yang ada
pada basis data, garis putus-putus menyatakan relasi logis tanpa kunci asing, dan angka
1 atau N pada ujung garis menunjukkan kardinalitas relasi. Kolom lengkap setiap tabel
tetap mengikuti skema basis data; kotak ERD hanya menampilkan kolom kunci dan kolom
penting agar terbaca pada ukuran kertas A5. Seluruh ERD digambar langsung di dalam
dokumen dari representasi DBML skema tabel.

// Judul gambar tidak boleh tertinggal sendirian di akhir halaman.
#show figure.caption: it => block(sticky: true, it)

==== ERD Tabel Inti dan Registrasi

Tabel inti SIMRS Khanza yang menjadi konteks bagi fitur klinis ditunjukkan pada gambar
berikut. Satu pasien (`pasien`) dapat memiliki banyak kunjungan (`reg_periksa`) yang
dibedakan oleh `no_rawat`. Setiap kunjungan menunjuk satu dokter (`dokter`), satu cara
bayar (`penjab`), dan satu pasien. Tabel `dokter` maupun `petugas` masing-masing
terhubung satu-ke-satu ke `pegawai` melalui `nik`, dan `petugas.kd_jbtn` mengacu ke
`jabatan.kd_jbtn`. Kunci utama `dokter` dan `petugas` sekaligus berfungsi sebagai kunci
asing ke `pegawai.nik`.

#erd-identitas-registrasi()

==== ERD Fitur Pemeriksaan Pasien

Pemeriksaan dicatat pada tabel `pemeriksaan_ralan` atau `pemeriksaan_ranap` sesuai nilai
`reg_periksa.status_lanjut`. Kedua tabel pemeriksaan memakai kunci utama gabungan
`(no_rawat, tgl_perawatan, jam_rawat)` sehingga satu kunjungan dapat memiliki banyak
pemeriksaan. Kolom `nip` mengacu ke `pegawai.nik` sebagai pemeriksa. Kolom NOT NULL
seperti `tensi`, `spo2`, `kesadaran`, `penilaian`, `rtl`, `instruksi`, dan `evaluasi`
wajib diisi, sedangkan `lingkar_perut` hanya ada pada tabel rawat jalan.

#erd-pemeriksaan-pasien()

==== ERD Fitur Instalasi Gawat Darurat

Formulir IGD terdiri atas triase dan kajian keperawatan yang keduanya berinduk pada satu
kunjungan (`reg_periksa.no_rawat`). ERD triase ditunjukkan pada gambar berikut, sedangkan
ERD kajian keperawatan pada gambar setelahnya.

*Triase IGD.* Tabel `data_triase_igd` menyimpan data kedatangan dan tanda vital dengan
kunci utama `no_rawat`, lalu `data_triase_igdprimer` untuk skala 1–2 dan
`data_triase_igdsekunder` untuk skala 3–5 yang masing-masing berbagi kunci `no_rawat`.
Butir yang dipilih dicatat pada lima tabel `data_triase_igddetail_skala1` sampai
`data_triase_igddetail_skala5` dengan kunci utama gabungan `(no_rawat, kode_skalaN)`,
mengacu ke master masing-masing melalui `master_triase_skala1` sampai
`master_triase_skala5` dan `master_triase_pemeriksaan`. Kode kasus mengacu ke
`master_triase_macam_kasus`. Petugas triase dicatat pada kolom `nik` yang mengacu ke
`pegawai.nik`. Pada gambar, tabel detail skala digabung menjadi satu kotak karena
susunannya sama untuk kelima skala.

#erd-triase-igd()

*Kajian Keperawatan IGD.* Tabel `penilaian_awal_keperawatan_igd` menyimpan satu kajian
per kunjungan dengan kunci utama `no_rawat`, mencatat sumber informasi, keluhan,
pemeriksaan fisik per sistem tubuh, penilaian nyeri, dan risiko jatuh, sedangkan `nip`
mengacu ke `petugas.nip` sebagai perawat pengkaji. Masalah keperawatan terpilih
disimpan pada `penilaian_awal_keperawatan_igd_masalah` yang mengacu ke
`master_masalah_keperawatan_igd`, dan rencana keperawatan terpilih pada
`penilaian_awal_keperawatan_ralan_rencana_igd` yang mengacu ke
`master_rencana_keperawatan_igd`; tabel master rencana juga mengacu ke master masalah
melalui `kode_masalah`. Kedua tabel penghubung memakai kunci utama gabungan.

#erd-kajian-keperawatan-igd()

==== ERD Fitur Tindakan Rawat Jalan

Catatan tindakan rawat jalan tersebar pada tiga tabel menurut pelaksananya, yaitu
`rawat_jl_dr` untuk tindakan dokter, `rawat_jl_pr` untuk tindakan petugas, dan
`rawat_jl_drpr` untuk tindakan dokter bersama petugas. Ketiganya memakai kunci utama
gabungan yang memuat `no_rawat`, `kd_jenis_prw`, identitas pelaksana, dan waktu tindakan
(`tgl_perawatan`, `jam_rawat`), lalu mengacu ke `reg_periksa`, `jns_perawatan`, `dokter`,
serta `petugas`. Kolom biaya seperti `material`, `bhp`, `kso`, `menejemen`,
`tarif_tindakandr`, dan `tarif_tindakanpr` disalin dari master `jns_perawatan` agar
nilainya tidak berubah ketika tarif master diperbarui; `stts_bayar` mencatat status
pembayaran. Relasi `jns_perawatan.kd_pj` dan `reg_periksa.kd_dokter` tidak digambar
pada ERD ini karena sudah tampak pada ERD tabel inti.

#erd-tindakan-rawat-jalan()

==== ERD Fitur Aplikasi Desktop Emergency Code

Aplikasi _desktop_ membaca dan mengubah `panic_alerts` serta menerima daftar kode darurat
melalui _polling_. Setiap kode darurat dimiliki satu pengguna (`users.id`), dan
pengiriman notifikasinya dicatat pada `notification_logs` dengan kunci asing
`panic_alert_id`. Penghapusan pengguna atau alert induk ikut menghapus baris turunannya
(_cascade on delete_). Rincian kolom `panic_alerts` dan `notification_logs` diuraikan
pada fitur kode darurat aplikasi _mobile_.

#erd-desktop-emergency-code()

==== ERD Fitur Autentikasi dan Halaman Pengguna

Akun pengguna disimpan pada `users` dengan kunci utama UUID (`id`) dan `email` unik.
Peran pengguna dihubungkan melalui tabel `role_user` yang memakai kunci utama gabungan
`(role_id, user_id)` mengacu ke `roles` dan `users`. Token Firebase Cloud Messaging
setiap perangkat disimpan pada `device_tokens`; satu perangkat diidentifikasi oleh
`device_id` yang unik sehingga pembaruan token tidak menambah baris baru. Kolom
`user_id` bersifat opsional karena pengguna belum tentu sudah masuk, dan `is_active`
menandai token yang masih berlaku. Peran yang ditampilkan pada halaman profil pengguna
dibaca dari relasi `role_user` tersebut.

#erd-autentikasi-pengguna()

==== ERD Fitur Kode Darurat pada Aplikasi Mobile

Kode darurat yang dikirim dari aplikasi _mobile_ disimpan pada `panic_alerts` dengan
kunci utama UUID dan kunci asing `user_id` ke `users.id`. Kolom `location`,
`gps_coordinates`, `audio_path`, `code_type` (`RED` atau `BLUE`), `status` (`AKTIF`,
`NONAKTIF`, `DITANGANI`, `SELESAI`, atau `DIBATALKAN`), dan `is_simulation` menyimpan
data kejadian. Setiap pengiriman notifikasi dicatat pada `notification_logs` dengan
`status` `SENT` atau `FAILED`. Selain itu, pengiriman kode darurat dituliskan ke kotak
masuk setiap pengguna pada tabel `notifications`, yang juga dipakai notifikasi kustom.
Relasi `notifications.source_id` ke `panic_alerts.id` bersifat logis karena nilai yang
sama dapat mengacu ke `custom_notifications.id`; tabel tujuan ditentukan oleh
`source_type`.

#erd-kode-darurat-mobile()

==== ERD Fitur Notifikasi Kustom dan Kotak Masuk

Admin mengirim notifikasi melalui `custom_notifications`. Tabel ini mencatat
`sender_id` (kunci asing ke `users.id`), `title`, `body`, `target_type` (`user` atau
`group`), `target_value` (UUID pengguna atau nama peran), `status` (`pending`, `sent`,
atau `failed`), `sent_count`, dan `error_message`. Untuk setiap penerima, salinan
notifikasi disimpan pada `notifications` dengan `user_id` mengacu ke `users.id`,
`source_type` (`code_red`, `code_blue`, atau `custom`), `source_id`, `data` berisi
muatan JSON untuk aplikasi _mobile_, serta `status` baca (`unread` atau `read`).
Pengiriman notifikasi kustom memakai token perangkat pada `device_tokens`. Garis
putus-putus pada gambar menunjukkan relasi logis `notifications.source_id` ke tabel
asalnya.

#erd-notifikasi-kustom()

==== ERD Fitur Blog

Artikel informasi kesehatan disimpan pada tabel `blogs` dengan kunci utama UUID. Kolom
`slug` bersifat unik dan menjadi penanda URL artikel, `thumbnail` menyimpan alamat gambar
sampul, `content` bertipe LONGTEXT menyimpan isi HTML, `status` bernilai `draft` atau
`published`, dan `published_at` mencatat waktu artikel pertama kali diterbitkan. Tabel
ini berdiri sendiri tanpa relasi ke tabel lain.

#erd-blog()

==== ERD Fitur Laporan dan Permintaan

Pengaduan _bug_, permintaan fitur, dan laporan lain dicatat pada `report_requests`
dengan kunci utama UUID dan kunci asing `user_id` ke `users.id`. Kolom `type` bernilai
`pengaduan_bug`, `request_fitur`, atau `lainnya`; `screenshot_path` menyimpan jalur
berkas lokal atau alamat berawalan `external:` dari web manajemen; `unit_pelapor` dan
`unit_tujuan` menyimpan unit asal dan unit yang dituju; serta `status` bernilai `open`,
`in_progress`, `resolved`, atau `closed`.

#erd-laporan-permintaan()

==== ERD Fitur Manajemen Hak Akses dan Pemetaan Akun Khanza

Hak akses berbasis peran memakai tabel `users`, `roles`, dan `permissions` yang
dihubungkan oleh tiga tabel pivot: `role_user` (peran milik pengguna), `permission_role`
(izin milik peran), dan `permission_user` (izin langsung milik pengguna). Setiap pivot
memakai kunci utama gabungan dari kedua kolomnya sehingga satu pasangan tidak dapat
tercatat dua kali. Kolom `permissions.category` mengelompokkan izin per modul pada
halaman pengelolaan peran. Pemetaan akun disimpan pada `akun_khanza` dengan kunci utama
UUID dan kunci asing `user_id` ke `users.id`; satu pengguna hanya memiliki satu pemetaan
yang dijaga validasi layanan API. Kolom `id_user_khanza` bersifat unik dan menyimpan
pengenal Khanza terenkripsi AES dalam bentuk base64. Garis putus-putus pada gambar
menunjukkan relasi logis lintas basis data: setelah didekripsi, nilai tersebut
dicocokkan ke `dokter.kd_dokter` atau `petugas.nip` untuk menentukan peran pengguna.
Hampir seluruh kunci asing tabel tambahan memakai aturan _cascade on delete_.

#erd-manajemen-hak-akses()

==== ERD Fitur Tindakan Rawat Inap

Tindakan rawat inap dicatat pada `rawat_inap_dr` (dokter), `rawat_inap_pr` (petugas),
dan `rawat_inap_drpr` (dokter bersama petugas) dengan susunan yang sama seperti tindakan
rawat jalan, kecuali kolom `stts_bayar` yang tidak terdapat pada tabel rawat inap. Master
tindakan rawat inap adalah `jns_perawatan_inap` yang menambahkan kolom `kd_bangsal` dan
`kelas` untuk membedakan bangsal serta kelas perawatan. Ketiga tabel tindakan mengacu ke
`reg_periksa`, `jns_perawatan_inap`, `dokter`, dan `petugas`.

#erd-tindakan-rawat-inap()

=== Perancangan Hak Akses

Hak akses dirancang menggunakan model _Role-Based Access Control_ (RBAC), yaitu izin
dikelompokkan ke dalam peran lalu peran ditetapkan kepada pengguna @ferraiolo-rbac.
Nama izin disusun dengan pola `aksi-sumber_daya`, misalnya `read-doctor-patient`,
`create-tindakan-ralan-dokter`, dan `read-igd-triase`, sehingga setiap izin dapat
langsung dikenali operasi dan sumber datanya.

Kendali akses dirancang berlapis sebagai berikut.

+ *Lapis rute*, yaitu _middleware_ izin atau peran pada setiap _endpoint_ yang menolak
  permintaan tanpa kewenangan dengan kode `403`.
+ *Lapis cakupan data*, yaitu _controller_ membatasi data yang dikembalikan sesuai
  identitas pengguna, misalnya dokter hanya melihat pasien yang ditanganinya.
+ *Lapis tampilan*, yaitu aplikasi klien menyembunyikan menu dan tab yang tidak sesuai
  dengan izin pengguna.

Lapis tampilan hanya berfungsi untuk kenyamanan pengguna, sedangkan keputusan akhir
tetap berada pada lapis rute dan lapis cakupan data di server. Dengan demikian,
kesalahan pada aplikasi klien tidak dapat membuka akses terhadap data yang tidak
seharusnya.

Izin yang berlaku bagi seorang pengguna merupakan gabungan izin yang diberikan langsung
dan izin dari seluruh peran yang dimilikinya. Pada lapis rute, satu _endpoint_ dapat
mensyaratkan beberapa izin alternatif, dan permintaan diloloskan apabila pengguna memiliki
salah satunya. Lapis cakupan data bergantung pada pemetaan akun Hasta Khanza ke dokter
atau petugas SIMRS Khanza. Pemetaan tersebut sekaligus menentukan peran dokter, petugas,
dan perawat secara otomatis, sedangkan peran lain seperti admin tetap diatur secara
manual oleh admin.

=== Spesifikasi Perangkat

Spesifikasi perangkat keras yang digunakan dalam pengembangan dan pengoperasian sistem
ditunjukkan pada tabel berikut.

// TODO: lengkapi kolom spesifikasi dengan data perangkat yang sebenarnya
// (prosesor, RAM, penyimpanan, versi OS) bila sudah diketahui.
#figure(
  caption: [Spesifikasi Perangkat Keras],
  table(
    columns: (0.9cm, 1.35fr, 1.3fr, 1.2fr),
    align: (center, left, left, left),
    [*No*], [*Komponen*], [*Fungsi*], [*Spesifikasi*],
    [1.], [Server aplikasi], [Menjalankan layanan REST API Laravel dan aplikasi web
      manajemen], [Server rumah sakit dengan PHP dan web server],
    [2.], [Server basis data], [Menyimpan data SIMRS Khanza dan tabel tambahan Hasta
      Khanza], [Server MySQL rumah sakit],
    [3.], [Komputer pengembangan], [Menulis, menjalankan, dan menguji kode program],
      [Laptop pengembang],
    [4.], [Perangkat _mobile_], [Menjalankan dan menguji aplikasi _mobile_ Hasta
      Khanza], [Ponsel Android],
    [5.], [Komputer unit pelayanan], [Menjalankan aplikasi _desktop_ Emergency Code],
      [Komputer Windows dengan mikrofon dan pengeras suara],
    [6.], [Komputer admin], [Mengakses aplikasi web manajemen], [Komputer dengan
      peramban web],
  ),
)

Spesifikasi perangkat lunak yang digunakan ditunjukkan pada tabel berikut.

#allow-table-break[
  #figure(
    caption: [Spesifikasi Perangkat Lunak],
    table(
      columns: (0.9cm, 1fr, 1.6fr, 1fr),
      align: (center, left, left, left),
      table.header(
        [*No*], [*Komponen*], [*Fungsi*], [*Keterangan*],
      ),
      [1.], [PHP], [Bahasa pemrograman layanan API dan aplikasi web], [Sisi server],
      [2.], [Laravel], [_Framework_ layanan REST API dan aplikasi web manajemen],
        [Dengan Laravel Sanctum],
      [3.], [Tailwind CSS], [Penataan antarmuka aplikasi web manajemen], [Aplikasi web],
      [4.], [Dart dan Flutter], [Pengembangan aplikasi _mobile_], [Android dan Flutter
        Web],
      [5.], [C\# dan WinForms], [Pengembangan aplikasi _desktop_ Emergency Code],
        [.NET 8, pustaka NAudio],
      [6.], [Firebase Cloud Messaging], [Pengiriman _push notification_ kode darurat dan
        notifikasi kustom ke aplikasi _mobile_], [Layanan _cloud_],
      [7.], [MySQL], [Sistem manajemen basis data], [Basis data SIMRS Khanza],
      [8.], [SIMRS Khanza], [Sistem informasi rumah sakit yang menjadi acuan alur
        proses dan struktur data], [Sudah berjalan],
      [9.], [HeidiSQL dan DBeaver], [Pengamatan struktur basis data dan pengujian
        kueri], [Klien basis data],
      [10.], [Bruno], [Dokumentasi dan pengujian _endpoint_ REST API], [Klien API],
      [11.], [Git], [Pengelolaan versi dan kolaborasi kode program], [_Version control_],
    ),
  )
]
