// ============================================================
// BAB IV ANALISIS DAN PERANCANGAN SISTEM
// Diselaraskan dengan Bab I (metodologi), Bab III (teknologi),
// dan Bab V (sebelas komponen yang diimplementasikan).
// ============================================================

#import "../../template/lib.typ": *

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

Rincian kolom setiap tabel diuraikan dalam dua kelompok. Kelompok pertama adalah tabel
tambahan Hasta Khanza yang dibuat melalui _migration_ Laravel. Kelompok kedua adalah
tabel SIMRS Khanza yang sudah ada, dan hanya kolom yang dibaca atau ditulis oleh Hasta
Khanza yang dicantumkan. Tipe data ditulis sesuai tipe pada MySQL. Kolom `created_at`
dan `updated_at` bertipe TIMESTAMP yang diisi otomatis oleh Laravel ditulis dalam satu
baris.

// Gaya isi tabel rancangan: huruf lebih kecil, rata kiri, dan nama kode
// boleh dipotong setelah "_" atau "." agar tidak meluber dari sel.
#let gaya-tabel(body) = {
  show table: set text(size: 9pt)
  show table: set par(justify: false)
  show raw.where(block: false): it => text(
    font: "DejaVu Sans Mono",
    size: 8pt,
    it.text.replace("_", "_\u{200B}").replace(".", ".\u{200B}"),
  )
  body
}

// Tabel rancangan: Kolom | Tipe Data | Keterangan.
// pecah: true untuk tabel panjang yang boleh berlanjut ke halaman berikutnya.
#let rancangan(judul, pecah: false, ..isi) = {
  let fig = figure(
    caption: judul,
    gaya-tabel(table(
      columns: (1.45fr, 1.25fr, 2fr),
      align: (left, left, left),
      table.header([*Kolom*], [*Tipe Data*], [*Keterangan*]),
      ..isi,
    )),
  )
  if pecah { allow-table-break(fig) } else { fig }
}

// Judul tabel tidak boleh tertinggal sendirian di akhir halaman.
#show figure.caption: it => block(sticky: true, it)

// Baris judul untuk tabel yang memuat beberapa tabel basis data.
#let grup(nama) = table.cell(colspan: 3, fill: luma(235))[*Tabel #nama*]

#let waktu = ([`created_at`, `updated_at`], [TIMESTAMP], [Waktu pembuatan dan
  pembaruan data.])

==== Rancangan Tabel Tambahan Hasta Khanza

Tabel `users` menyimpan akun seluruh pengguna aplikasi _mobile_, web manajemen, dan
_desktop_, dan menjadi induk bagi hampir semua tabel tambahan lainnya.

#rancangan([Rancangan Tabel `users`],
  [`id`], [CHAR(36)], [Kunci utama berupa UUID.],
  [`name`], [VARCHAR(255)], [Nama pengguna.],
  [`email`], [VARCHAR(255)], [Email untuk login, bersifat unik.],
  [`email_verified_at`], [TIMESTAMP NULL], [Waktu verifikasi email.],
  [`password`], [VARCHAR(255)], [Kata sandi dalam bentuk _hash_.],
  [`remember_token`], [VARCHAR(100) NULL], [Token sesi "ingat saya".],
  ..waktu,
)

Tabel `roles` dan `permissions` menyimpan daftar peran dan izin. Kolom `category` pada
tabel izin dipakai untuk mengelompokkan izin per modul pada halaman pengelolaan peran.

#rancangan([Rancangan Tabel `roles`],
  [`id`], [CHAR(36)], [Kunci utama berupa UUID.],
  [`name`], [VARCHAR(255)], [Nama peran, misalnya `admin`, `dokter`, `perawat`, atau
    `petugas`; bersifat unik.],
  ..waktu,
)

#rancangan([Rancangan Tabel `permissions`],
  [`id`], [CHAR(36)], [Kunci utama berupa UUID.],
  [`name`], [VARCHAR(255)], [Nama izin dengan pola `aksi-sumber_daya`, misalnya
    `read-igd`; bersifat unik.],
  [`category`], [VARCHAR(255) NULL], [Kategori modul, misalnya `user`, `rbac`,
    `code-red`, atau `blog`; diberi indeks.],
  ..waktu,
)

Hubungan banyak-ke-banyak antara pengguna, peran, dan izin disimpan pada tiga tabel
penghubung. Setiap tabel penghubung memakai kunci utama gabungan dari kedua kolomnya,
sehingga satu pasangan tidak dapat tercatat dua kali.

#rancangan([Rancangan Tabel Penghubung RBAC],
  grup[`role_user`],
  [`role_id`], [CHAR(36)], [Kunci asing ke `roles.id`.],
  [`user_id`], [CHAR(36)], [Kunci asing ke `users.id`.],
  grup[`permission_role`],
  [`permission_id`], [CHAR(36)], [Kunci asing ke `permissions.id`.],
  [`role_id`], [CHAR(36)], [Kunci asing ke `roles.id`.],
  grup[`permission_user`],
  [`permission_id`], [CHAR(36)], [Kunci asing ke `permissions.id`; izin langsung
    tanpa melalui peran.],
  [`user_id`], [CHAR(36)], [Kunci asing ke `users.id`.],
)

Tabel `device_tokens` menyimpan token Firebase Cloud Messaging setiap perangkat. Satu
perangkat diidentifikasi oleh `device_id`, sehingga pembaruan token tidak menambah baris
baru.

#rancangan([Rancangan Tabel `device_tokens`],
  [`id`], [BIGINT UNSIGNED], [Kunci utama, bertambah otomatis.],
  [`user_id`], [CHAR(36) NULL], [Kunci asing ke `users.id`; diberi indeks.],
  [`device_id`], [VARCHAR(255)], [Pengenal perangkat, bersifat unik.],
  [`device_token`], [TEXT], [Token FCM terbaru milik perangkat.],
  [`device_type`], [VARCHAR(255) NULL], [Jenis perangkat: `android`, `ios`, atau
    `web`.],
  [`device_name`], [VARCHAR(255) NULL], [Nama perangkat.],
  [`is_active`], [TINYINT(1)], [Penanda token aktif, bawaan 1; diberi indeks.],
  ..waktu,
)

Tabel `panic_alerts` menyimpan setiap kode darurat yang dikirim dari aplikasi _mobile_
maupun aplikasi _desktop_, sedangkan `notification_logs` mencatat hasil pengiriman
notifikasinya.

#rancangan([Rancangan Tabel `panic_alerts`],
  [`id`], [CHAR(36)], [Kunci utama berupa UUID.],
  [`user_id`], [CHAR(36)], [Kunci asing ke `users.id`, yaitu pengirim kode darurat.],
  [`location`], [VARCHAR(255)], [Unit atau lokasi kejadian.],
  [`gps_coordinates`], [VARCHAR(255) NULL], [Koordinat GPS pengirim.],
  [`audio_path`], [VARCHAR(255) NULL], [Jalur berkas rekaman suara pada penyimpanan
    server.],
  [`code_type`], [VARCHAR(255)], [Jenis kode, yaitu `RED` atau `BLUE`.],
  [`status`], [ENUM], [Status alert: `AKTIF`, `NONAKTIF`, `DITANGANI`, `SELESAI`, atau
    `DIBATALKAN`; bawaan `AKTIF`.],
  [`is_simulation`], [TINYINT(1) NULL], [Penanda latihan atau simulasi.],
  ..waktu,
)

#rancangan([Rancangan Tabel `notification_logs`],
  [`id`], [CHAR(36)], [Kunci utama berupa UUID.],
  [`panic_alert_id`], [CHAR(36)], [Kunci asing ke `panic_alerts.id`.],
  [`type`], [VARCHAR(255)], [Jenis kode darurat yang dikirim.],
  [`message`], [TEXT], [Pengenal pesan FCM bila berhasil, atau pesan galat bila
    gagal.],
  [`status`], [VARCHAR(255)], [Hasil pengiriman: `SENT` atau `FAILED`.],
  ..waktu,
)

Tabel `custom_notifications` menyimpan riwayat notifikasi kustom yang dikirim admin,
sedangkan `notifications` menyimpan isi kotak masuk setiap pengguna untuk kode darurat
maupun notifikasi kustom.

#rancangan([Rancangan Tabel `custom_notifications`],
  [`id`], [CHAR(36)], [Kunci utama berupa UUID.],
  [`sender_id`], [CHAR(36)], [Kunci asing ke `users.id`, yaitu admin pengirim.],
  [`title`], [VARCHAR(150)], [Judul notifikasi.],
  [`body`], [TEXT], [Isi notifikasi.],
  [`target_type`], [ENUM], [Jenis target: `user` atau `group`.],
  [`target_value`], [VARCHAR(100)], [ID pengguna atau nama peran tujuan.],
  [`status`], [ENUM], [Status pengiriman: `pending`, `sent`, atau `failed`.],
  [`sent_count`], [INT UNSIGNED], [Jumlah perangkat yang berhasil menerima.],
  [`error_message`], [TEXT NULL], [Pesan galat bila sebagian atau seluruh pengiriman
    gagal.],
  ..waktu,
)

#rancangan([Rancangan Tabel `notifications`],
  [`id`], [CHAR(36)], [Kunci utama berupa UUID.],
  [`user_id`], [CHAR(36)], [Kunci asing ke `users.id`, yaitu penerima.],
  [`source_type`], [VARCHAR(30)], [Asal notifikasi: `code_red`, `code_blue`, atau
    `custom`.],
  [`source_id`], [CHAR(36)], [ID baris asal pada `panic_alerts` atau
    `custom_notifications`.],
  [`title`], [VARCHAR(255)], [Judul notifikasi.],
  [`body`], [TEXT], [Isi notifikasi.],
  [`data`], [JSON NULL], [Muatan khusus tiap jenis, misalnya status alert dan alamat
    rekaman.],
  [`status`], [VARCHAR(10)], [Status baca: `unread` atau `read`.],
  ..waktu,
)

Tabel `blogs` menyimpan artikel informasi kesehatan, sedangkan `report_requests`
menyimpan pengaduan _bug_, permintaan fitur, dan laporan lain dari petugas.

#rancangan([Rancangan Tabel `blogs`],
  [`id`], [CHAR(36)], [Kunci utama berupa UUID.],
  [`title`], [VARCHAR(255)], [Judul artikel.],
  [`slug`], [VARCHAR(255)], [Penanda URL yang dibentuk dari judul; bersifat unik.],
  [`thumbnail`], [VARCHAR(255) NULL], [Alamat gambar sampul.],
  [`content`], [LONGTEXT], [Isi artikel dalam format HTML.],
  [`status`], [ENUM], [Status artikel: `draft` atau `published`; bawaan `draft`.],
  [`published_at`], [TIMESTAMP NULL], [Waktu pertama kali artikel diterbitkan.],
  ..waktu,
)

#rancangan([Rancangan Tabel `report_requests`],
  [`id`], [CHAR(36)], [Kunci utama berupa UUID.],
  [`user_id`], [CHAR(36)], [Kunci asing ke `users.id`, yaitu pelapor.],
  [`type`], [ENUM], [Jenis laporan: `pengaduan_bug`, `request_fitur`, atau `lainnya`.],
  [`title`], [VARCHAR(150)], [Judul laporan.],
  [`description`], [TEXT], [Uraian laporan.],
  [`screenshot_path`], [VARCHAR(255) NULL], [Jalur berkas lokal, atau alamat
    berawalan `external:` dari web manajemen.],
  [`unit_pelapor`], [VARCHAR(100)], [Unit asal pelapor.],
  [`unit_tujuan`], [VARCHAR(100)], [Unit yang dituju.],
  [`status`], [ENUM], [Status: `open`, `in_progress`, `resolved`, atau `closed`;
    bawaan `open`.],
  ..waktu,
)

Tabel `akun_khanza` menghubungkan pengguna Hasta Khanza dengan identitas dokter atau
petugas pada SIMRS Khanza.

#rancangan([Rancangan Tabel `akun_khanza`],
  [`id`], [CHAR(36)], [Kunci utama berupa UUID.],
  [`user_id`], [CHAR(36)], [Kunci asing ke `users.id`; satu pengguna hanya memiliki
    satu pemetaan.],
  [`id_user_khanza`], [VARCHAR(255)], [Kode dokter atau NIP petugas yang dienkripsi AES
    lalu disimpan sebagai base64; bersifat unik.],
  ..waktu,
)

==== Kolom Tabel SIMRS Khanza yang Digunakan

Tabel SIMRS Khanza tidak diubah strukturnya. Tabel-tabel berikut hanya memuat kolom yang
dibaca atau ditulis oleh layanan API, sedangkan kolom lain tetap dikelola oleh aplikasi
_desktop_ SIMRS Khanza. Kolom bertanda NOT NULL wajib diisi ketika Hasta Khanza menulis
data, sehingga menjadi acuan validasi pada layanan API.

#rancangan([Kolom Tabel `reg_periksa` yang Digunakan],
  pecah: true,
  [`no_rawat`], [VARCHAR(17)], [Kunci utama, nomor rawat setiap kunjungan.],
  [`no_reg`], [VARCHAR(8) NULL], [Nomor antrean registrasi.],
  [`tgl_registrasi`], [DATE NULL], [Tanggal registrasi.],
  [`jam_reg`], [TIME NULL], [Jam registrasi.],
  [`kd_dokter`], [VARCHAR(20) NULL], [Kunci asing ke `dokter`; dokter penanggung
    jawab.],
  [`no_rkm_medis`], [VARCHAR(15) NULL], [Kunci asing ke `pasien`; nomor rekam medis.],
  [`kd_poli`], [CHAR(5) NULL], [Kode poliklinik tujuan.],
  [`stts`], [ENUM NULL], [Status pelayanan, misalnya `Belum`, `Sudah`, atau `Batal`.],
  [`status_lanjut`], [ENUM NOT NULL], [Jenis pelayanan: `Ralan` atau `Ranap`.],
  [`kd_pj`], [CHAR(3) NOT NULL], [Kunci asing ke `penjab`; cara bayar.],
  [`umurdaftar`], [INT NULL], [Umur pasien saat registrasi.],
  [`sttsumur`], [ENUM NULL], [Satuan umur: `Th`, `Bl`, atau `Hr`.],
  [`status_bayar`], [ENUM NOT NULL], [Status pembayaran.],
)

#rancangan([Kolom Tabel Referensi Pasien, Tenaga Medis, dan Penjamin yang Digunakan],
  pecah: true,
  grup[`pasien`],
  [`no_rkm_medis`], [VARCHAR(15)], [Kunci utama, nomor rekam medis.],
  [`nm_pasien`], [VARCHAR(40) NULL], [Nama pasien.],
  [`no_ktp`], [VARCHAR(20) NULL], [Nomor KTP.],
  [`jk`], [ENUM('L','P') NULL], [Jenis kelamin.],
  [`tgl_lahir`], [DATE NULL], [Tanggal lahir.],
  [`alamat`], [VARCHAR(200) NULL], [Alamat pasien.],
  [`no_tlp`], [VARCHAR(40) NULL], [Nomor telepon.],
  grup[`dokter`],
  [`kd_dokter`], [VARCHAR(20)], [Kunci utama, sekaligus kunci asing ke `pegawai.nik`.],
  [`nm_dokter`], [VARCHAR(50) NULL], [Nama dokter.],
  [`status`], [ENUM('0','1')], [Status aktif dokter.],
  grup[`petugas`],
  [`nip`], [VARCHAR(20)], [Kunci utama, sekaligus kunci asing ke `pegawai.nik`.],
  [`nama`], [VARCHAR(50) NULL], [Nama petugas.],
  [`kd_jbtn`], [CHAR(4) NULL], [Kode jabatan; dipakai untuk menentukan perawat.],
  [`status`], [ENUM('0','1') NULL], [Status aktif petugas; `1` berarti aktif.],
  grup[`pegawai`],
  [`nik`], [VARCHAR(20)], [Nomor induk pegawai, bersifat unik; acuan kolom `nik`
    pada triase.],
  [`nama`], [VARCHAR(50)], [Nama pegawai.],
  grup[`penjab`],
  [`kd_pj`], [CHAR(3)], [Kunci utama, kode cara bayar.],
  [`png_jawab`], [VARCHAR(30)], [Nama penanggung biaya, misalnya BPJS atau umum.],
  [`nama_perusahaan`], [VARCHAR(60)], [Nama perusahaan penjamin.],
)

Tabel `pemeriksaan_ralan` dan `pemeriksaan_ranap` memiliki susunan kolom yang sama,
kecuali kolom `lingkar_perut` yang hanya ada pada rawat jalan. Kunci utamanya merupakan
gabungan nomor rawat, tanggal, dan jam pemeriksaan.

#rancangan([Kolom Tabel `pemeriksaan_ralan` dan `pemeriksaan_ranap` yang Digunakan],
  pecah: true,
  [`no_rawat`], [VARCHAR(17)], [Bagian kunci utama; kunci asing ke `reg_periksa`.],
  [`tgl_perawatan`], [DATE], [Bagian kunci utama; tanggal pemeriksaan.],
  [`jam_rawat`], [TIME], [Bagian kunci utama; jam pemeriksaan.],
  [`suhu_tubuh`], [VARCHAR(5) NULL], [Suhu tubuh.],
  [`tensi`], [VARCHAR(8) NOT NULL], [Tekanan darah.],
  [`nadi`, `respirasi`], [VARCHAR(3) NULL], [Denyut nadi dan laju napas.],
  [`tinggi`, `berat`], [VARCHAR(5) NULL], [Tinggi dan berat badan.],
  [`spo2`], [VARCHAR(3) NOT NULL], [Saturasi oksigen.],
  [`gcs`], [VARCHAR(10) NULL], [Skor _Glasgow Coma Scale_.],
  [`kesadaran`], [ENUM NOT NULL], [Tingkat kesadaran, misalnya `Compos Mentis`.],
  [`keluhan`, `pemeriksaan`], [VARCHAR(2000) NULL], [Keluhan dan hasil pemeriksaan
    fisik.],
  [`alergi`], [VARCHAR(80) NULL], [Riwayat alergi.],
  [`lingkar_perut`], [VARCHAR(5) NULL], [Lingkar perut; hanya rawat jalan.],
  [`penilaian`, `rtl`, `instruksi`, `evaluasi`], [VARCHAR(2000) NOT NULL],
    [Penilaian, rencana tindak lanjut, instruksi, dan evaluasi.],
  [`nip`], [VARCHAR(20) NOT NULL], [Kunci asing ke `pegawai.nik`; pemeriksa.],
)

Master tindakan rawat jalan dan rawat inap juga memiliki susunan yang hampir sama. Kolom
tarif yang dibaca bergantung pada jenis formulir tindakan.

#rancangan([Kolom Tabel `jns_perawatan` dan `jns_perawatan_inap` yang Digunakan],
  [`kd_jenis_prw`], [VARCHAR(15)], [Kunci utama, kode tindakan.],
  [`nm_perawatan`], [VARCHAR(80) NULL], [Nama tindakan.],
  [`material`, `bhp`, `kso`, `menejemen`], [DOUBLE], [Komponen biaya yang disalin ke
    catatan tindakan.],
  [`tarif_tindakandr`, `tarif_tindakanpr`], [DOUBLE NULL], [Jasa dokter dan jasa
    petugas.],
  [`total_byrdr`], [DOUBLE NULL], [Total tarif tindakan dokter.],
  [`total_byrpr`], [DOUBLE NULL], [Total tarif tindakan petugas.],
  [`total_byrdrpr`], [DOUBLE NOT NULL], [Total tarif tindakan dokter dan petugas.],
  [`kd_pj`], [CHAR(3)], [Kunci asing ke `penjab`.],
  [`status`], [ENUM('0','1')], [Status aktif tindakan.],
  [`kd_poli`], [CHAR(5)], [Poliklinik; hanya `jns_perawatan`.],
  [`kd_bangsal`, `kelas`], [CHAR(5), ENUM], [Bangsal dan kelas perawatan; hanya
    `jns_perawatan_inap`.],
)

Catatan tindakan disimpan pada enam tabel, yaitu tiga jenis formulir untuk rawat jalan
(`rawat_jl_dr`, `rawat_jl_pr`, `rawat_jl_drpr`) dan tiga untuk rawat inap
(`rawat_inap_dr`, `rawat_inap_pr`, `rawat_inap_drpr`). Kolom identitas pelaksana menjadi
bagian kunci utama gabungan.

#allow-table-break[
  #figure(
    caption: [Kolom Tabel Catatan Tindakan Rawat Jalan dan Rawat Inap],
    gaya-tabel(table(
      columns: (1.35fr, 1.25fr, 1fr, 1.8fr),
      align: (left, left, left, left),
      table.header([*Kolom*], [*Tipe Data*], [*Berlaku pada*], [*Keterangan*]),
      [`no_rawat`], [VARCHAR(17)], [semua], [Bagian kunci utama; kunci asing ke
        `reg_periksa`.],
      [`kd_jenis_prw`], [VARCHAR(15)], [semua], [Bagian kunci utama; kunci asing ke
        `jns_perawatan` atau `jns_perawatan_inap`.],
      [`kd_dokter`], [VARCHAR(20)], [`_dr`, `_drpr`], [Bagian kunci utama; kunci asing ke
        `dokter`.],
      [`nip`], [VARCHAR(20)], [`_pr`, `_drpr`], [Bagian kunci utama; kunci asing ke
        `petugas`.],
      [`tgl_perawatan`, `jam_rawat`], [DATE, TIME], [semua], [Bagian kunci utama; waktu
        tindakan.],
      [`material`, `bhp`, `kso`, `menejemen`], [DOUBLE], [semua], [Komponen biaya
        salinan dari master.],
      [`tarif_tindakandr`], [DOUBLE], [`_dr`, `_drpr`], [Jasa dokter.],
      [`tarif_tindakanpr`], [DOUBLE], [`_pr`, `_drpr`], [Jasa petugas.],
      [`biaya_rawat`], [DOUBLE NULL], [semua], [Total biaya tindakan.],
    )),
  )
]

Triase IGD tersimpan pada satu tabel induk, dua tabel jenis triase, dan lima tabel detail
skala. Kolom `id_observation_*` dan `id_composition` pada tabel-tabel triase tidak
digunakan oleh Hasta Khanza, sehingga tidak dicantumkan.

#rancangan([Kolom Tabel `data_triase_igd` yang Digunakan],
  [`no_rawat`], [VARCHAR(17)], [Kunci utama; kunci asing ke `reg_periksa`.],
  [`tgl_kunjungan`], [DATETIME], [Waktu kedatangan pasien.],
  [`cara_masuk`], [ENUM], [`Jalan`, `Brankar`, `Kursi Roda`, atau `Digendong`.],
  [`alat_transportasi`], [ENUM], [`-`, `AGD`, `Sendiri`, atau `Swasta`.],
  [`alasan_kedatangan`], [ENUM], [Asal kedatangan, misalnya `Datang Sendiri` atau
    `Rujukan`.],
  [`keterangan_kedatangan`], [VARCHAR(100)], [Keterangan kedatangan.],
  [`kode_kasus`], [VARCHAR(3)], [Kunci asing ke `master_triase_macam_kasus`.],
  [`tekanan_darah`], [VARCHAR(8)], [Tekanan darah.],
  [`nadi`, `pernapasan`, `saturasi_o2`], [VARCHAR(3)], [Nadi, laju napas, dan saturasi
    oksigen.],
  [`suhu`, `nyeri`], [VARCHAR(5)], [Suhu tubuh dan skala nyeri.],
)

#rancangan([Kolom Tabel Triase Primer, Sekunder, dan Detail Skala yang Digunakan],
  pecah: true,
  grup[`data_triase_igdprimer`],
  [`no_rawat`], [VARCHAR(17)], [Kunci utama; kunci asing ke `data_triase_igd`.],
  [`keluhan_utama`], [VARCHAR(400)], [Keluhan utama.],
  [`kebutuhan_khusus`], [ENUM], [`-`, `UPPA`, `Airborne`, atau `Dekontaminan`.],
  [`catatan`], [VARCHAR(100)], [Catatan triase.],
  [`plan`], [ENUM], [`Ruang Resusitasi` atau `Ruang Kritis`.],
  [`tanggaltriase`], [DATETIME], [Waktu triase.],
  [`nik`], [VARCHAR(20)], [Kunci asing ke `pegawai.nik`; petugas triase.],
  grup[`data_triase_igdsekunder`],
  [`no_rawat`], [VARCHAR(17)], [Kunci utama; kunci asing ke `data_triase_igd`.],
  [`anamnesa_singkat`], [VARCHAR(400)], [Anamnesis singkat.],
  [`catatan`], [VARCHAR(100)], [Catatan triase.],
  [`plan`], [ENUM], [`Zona Kuning` atau `Zona Hijau`.],
  [`tanggaltriase`], [DATETIME], [Waktu triase.],
  [`nik`], [VARCHAR(20)], [Kunci asing ke `pegawai.nik`; petugas triase.],
  grup[`data_triase_igddetail_skala1` sampai `data_triase_igddetail_skala5`],
  [`no_rawat`], [VARCHAR(17)], [Bagian kunci utama; kunci asing ke `reg_periksa`.],
  [`kode_skala1` sampai `kode_skala5`], [VARCHAR(3)], [Bagian kunci utama; kunci asing
    ke `master_triase_skala1` sampai `master_triase_skala5`.],
)

Tabel `penilaian_awal_keperawatan_igd` memiliki lebih dari enam puluh kolom yang
seluruhnya diisi melalui formulir kajian keperawatan. Kolom-kolom tersebut dikelompokkan
sesuai bagian formulir sebagai berikut.

#rancangan([Kelompok Kolom Tabel `penilaian_awal_keperawatan_igd`],
  pecah: true,
  [`no_rawat`], [VARCHAR(17)], [Kunci utama; kunci asing ke `reg_periksa`. Satu
    kunjungan hanya memiliki satu kajian.],
  [`tanggal`], [DATETIME], [Waktu pengkajian.],
  [`informasi`, `keluhan_utama`, `rpd`, `rpo`], [ENUM, TEXT], [Sumber informasi,
    keluhan, riwayat penyakit dahulu, dan riwayat pengobatan.],
  [`status_kehamilan`, `gravida`, `para`, `abortus`, `hpht`], [ENUM, VARCHAR(20)],
    [Riwayat kehamilan.],
  [`tekanan`, `pupil`, `neurosensorik`, `integumen`, `turgor`, `edema`, `mukosa`,
    `perdarahan`, `intoksikasi`], [ENUM], [Pemeriksaan fisik per sistem tubuh.],
  [`bab`, `xbab`, `kbab`, `wbab`, `bak`, `xbak`, `wbak`, `lbak`], [CHAR, VARCHAR],
    [Pola eliminasi buang air besar dan kecil.],
  [`psikologis`, `jiwa`, `perilaku`, `hubungan`, `tinggal_dengan`, `budaya`,
    `pendidikan_pj`, `edukasi`], [ENUM, VARCHAR], [Kondisi psikologis, sosial,
    budaya, dan kebutuhan edukasi beserta keterangannya.],
  [`kemampuan`, `aktifitas`, `alat_bantu`], [ENUM, VARCHAR], [Status fungsional.],
  [`nyeri`, `provokes`, `quality`, `lokasi`, `menyebar`, `skala_nyeri`, `durasi`,
    `nyeri_hilang`, `pada_dokter`], [ENUM, VARCHAR], [Penilaian nyeri; skala bernilai
    0 sampai 10.],
  [`berjalan_a`, `berjalan_b`, `berjalan_c`, `hasil`, `lapor`], [ENUM], [Penilaian
    risiko jatuh _Get Up and Go_ beserta hasilnya.],
  [`rencana`], [TEXT NOT NULL], [Rencana keperawatan dalam bentuk teks.],
  [`nip`], [VARCHAR(20) NOT NULL], [Kunci asing ke `petugas.nip`; perawat pengkaji.],
)

#rancangan([Kolom Tabel Masalah dan Rencana Keperawatan IGD],
  grup[`penilaian_awal_keperawatan_igd_masalah`],
  [`no_rawat`], [VARCHAR(17)], [Bagian kunci utama; kunci asing ke tabel kajian.],
  [`kode_masalah`], [VARCHAR(3)], [Bagian kunci utama; kunci asing ke
    `master_masalah_keperawatan_igd`.],
  grup[`penilaian_awal_keperawatan_ralan_rencana_igd`],
  [`no_rawat`], [VARCHAR(17)], [Bagian kunci utama; kunci asing ke tabel kajian.],
  [`kode_rencana`], [VARCHAR(3)], [Bagian kunci utama; kunci asing ke
    `master_rencana_keperawatan_igd`.],
)

==== Relasi Antartabel

Relasi antartabel tambahan Hasta Khanza ditunjukkan pada tabel berikut. Hampir seluruh
kunci asing memakai aturan _cascade on delete_, sehingga data turunan ikut terhapus
ketika pengguna atau alert induknya dihapus.

#allow-table-break[
  #figure(
    caption: [Relasi Antartabel Tambahan Hasta Khanza],
    gaya-tabel(table(
      columns: (1.9fr, 1.6fr, 1fr, 2fr),
      align: (left, left, center, left),
      table.header([*Kolom Asal*], [*Mengacu ke*], [*Relasi*], [*Keterangan*]),
      [`role_user.user_id`, `role_user.role_id`], [`users.id`, `roles.id`], [M : N],
        [Peran yang dimiliki pengguna.],
      [`permission_role.role_id`, `permission_role.permission_id`], [`roles.id`,
        `permissions.id`], [M : N], [Izin yang dimiliki peran.],
      [`permission_user.user_id`, `permission_user.permission_id`], [`users.id`,
        `permissions.id`], [M : N], [Izin langsung milik pengguna.],
      [`device_tokens.user_id`], [`users.id`], [1 : N], [Satu pengguna dapat memakai
        beberapa perangkat.],
      [`panic_alerts.user_id`], [`users.id`], [1 : N], [Pengguna pengirim kode
        darurat.],
      [`notification_logs.panic_alert_id`], [`panic_alerts.id`], [1 : N], [Riwayat
        pengiriman notifikasi per alert.],
      [`custom_notifications.sender_id`], [`users.id`], [1 : N], [Admin pengirim
        notifikasi kustom.],
      [`notifications.user_id`], [`users.id`], [1 : N], [Isi kotak masuk setiap
        pengguna.],
      [`notifications.source_id`], [`panic_alerts.id` atau `custom_notifications.id`],
        [N : 1], [Relasi logis tanpa kunci asing; tabel tujuan ditentukan oleh
        `source_type`.],
      [`report_requests.user_id`], [`users.id`], [1 : N], [Pelapor laporan.],
      [`akun_khanza.user_id`], [`users.id`], [1 : 1], [Keunikan dijaga validasi
        layanan API.],
      [`akun_khanza.id_user_khanza`], [`dokter.kd_dokter` atau `petugas.nip`], [1 : 1],
        [Relasi logis lintas basis data setelah didekripsi; tanpa kunci asing.],
    )),
  )
]

Relasi antartabel SIMRS Khanza yang digunakan mengikuti kunci asing yang sudah ada pada
basis data rumah sakit, sebagaimana ditunjukkan pada tabel berikut.

#allow-table-break[
  #figure(
    caption: [Relasi Antartabel SIMRS Khanza yang Digunakan],
    gaya-tabel(table(
      columns: (1.9fr, 1.6fr, 1fr, 2fr),
      align: (left, left, center, left),
      table.header([*Kolom Asal*], [*Mengacu ke*], [*Relasi*], [*Keterangan*]),
      [`reg_periksa.no_rkm_medis`], [`pasien.no_rkm_medis`], [N : 1], [Satu pasien
        memiliki banyak kunjungan.],
      [`reg_periksa.kd_dokter`], [`dokter.kd_dokter`], [N : 1], [Dokter penanggung
        jawab kunjungan.],
      [`reg_periksa.kd_pj`], [`penjab.kd_pj`], [N : 1], [Cara bayar kunjungan.],
      [`dokter.kd_dokter`, `petugas.nip`], [`pegawai.nik`], [1 : 1], [Setiap dokter dan
        petugas juga tercatat sebagai pegawai.],
      [`pemeriksaan_ralan.no_rawat`, `pemeriksaan_ranap.no_rawat`],
        [`reg_periksa.no_rawat`], [N : 1], [Banyak pemeriksaan dalam satu kunjungan.],
      [`pemeriksaan_ralan.nip`, `pemeriksaan_ranap.nip`], [`pegawai.nik`], [N : 1],
        [Pemeriksa.],
      [`rawat_jl_*.no_rawat`, `rawat_inap_*.no_rawat`], [`reg_periksa.no_rawat`],
        [N : 1], [Banyak tindakan dalam satu kunjungan.],
      [`rawat_jl_*.kd_jenis_prw`], [`jns_perawatan.kd_jenis_prw`], [N : 1], [Master
        tindakan rawat jalan.],
      [`rawat_inap_*.kd_jenis_prw`], [`jns_perawatan_inap.kd_jenis_prw`], [N : 1],
        [Master tindakan rawat inap.],
      [`rawat_*_dr.kd_dokter`, `rawat_*_drpr.kd_dokter`], [`dokter.kd_dokter`],
        [N : 1], [Dokter pelaksana tindakan.],
      [`rawat_*_pr.nip`, `rawat_*_drpr.nip`], [`petugas.nip`], [N : 1], [Petugas
        pelaksana tindakan.],
      [`data_triase_igd.no_rawat`], [`reg_periksa.no_rawat`], [1 : 1], [Satu triase per
        kunjungan.],
      [`data_triase_igdprimer.no_rawat`, `data_triase_igdsekunder.no_rawat`],
        [`data_triase_igd.no_rawat`], [1 : 1], [Ikut terhapus bersama baris induk.],
      [`data_triase_igdprimer.nik`, `data_triase_igdsekunder.nik`], [`pegawai.nik`],
        [N : 1], [Petugas triase.],
      [`data_triase_igddetail_skalaN.no_rawat`], [`reg_periksa.no_rawat`], [N : 1],
        [Tidak ikut terhapus bersama baris induk triase, sehingga dihapus lebih dahulu.],
      [`penilaian_awal_keperawatan_igd.no_rawat`], [`reg_periksa.no_rawat`], [1 : 1],
        [Satu kajian keperawatan per kunjungan.],
      [`penilaian_awal_keperawatan_igd.nip`], [`petugas.nip`], [N : 1], [Perawat
        pengkaji.],
      [`penilaian_awal_keperawatan_igd_masalah.no_rawat`,
        `penilaian_awal_keperawatan_ralan_rencana_igd.no_rawat`],
        [`penilaian_awal_keperawatan_igd.no_rawat`], [N : 1], [Daftar masalah dan
        rencana keperawatan per kajian.],
    )),
  )
]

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
