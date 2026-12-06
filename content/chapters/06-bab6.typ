// ============================================================
// BAB VI PENGUJIAN DAN EVALUASI
// Pengujian black-box per komponen, diselaraskan dengan
// kebutuhan fungsional pada Bab IV dan komponen pada Bab V.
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

// Judul tabel tidak boleh tertinggal sendirian di akhir halaman.
#show figure.caption: it => block(sticky: true, it)

// Tabel skenario: No | Skenario | Hasil yang Diharapkan | Hasil.
#let skenario(judul, ..isi) = allow-table-break(figure(
  caption: judul,
  {
    show table: set text(size: 10pt)
    table(
      columns: (0.8cm, 1.5fr, 2fr, 1.6cm),
      align: (center, left, left, center),
      table.header(
        [*No*], [*Skenario*], [*Hasil yang Diharapkan*], [*Hasil*],
      ),
      ..isi,
    )
  },
))

= PENGUJIAN DAN EVALUASI

Bab ini menjelaskan tahap pengujian terhadap komponen yang dikembangkan selama magang,
yang telah diuraikan pada Bab V. Pengujian dilakukan untuk memastikan setiap kebutuhan
fungsional pada Bab IV dapat dijalankan oleh pengguna sesuai perannya.

== Tujuan Pengujian

Pengujian bertujuan untuk memastikan bahwa setiap fitur yang dikembangkan berjalan
sesuai dengan kebutuhan fungsional yang telah ditetapkan, bahwa pembatasan hak akses
berlaku sesuai peran pengguna, serta bahwa data yang ditulis melalui Hasta Khanza
tersimpan dengan benar pada basis data SIMRS Khanza maupun tabel tambahan Hasta Khanza.
Hasil pengujian juga digunakan untuk menemukan kesalahan yang perlu diperbaiki sebelum
fitur digunakan oleh tenaga medis.

== Metode dan Lingkungan Pengujian

Pengujian menggunakan metode _black-box testing_, yaitu pengujian yang berfokus pada
kesesuaian masukan dan keluaran sistem tanpa memeriksa struktur kode di dalamnya.
Setiap skenario dijalankan dari sisi pengguna, kemudian hasil yang tampil dibandingkan
dengan hasil yang diharapkan. Pengujian dilakukan selama masa magang pada lingkungan
pengembangan yang terhubung dengan basis data SIMRS Khanza rumah sakit.

Lingkungan yang digunakan dalam pengujian adalah sebagai berikut.

+ *Aplikasi _mobile_*, dijalankan pada ponsel Android dan pada peramban sebagai Flutter
  Web.
+ *Aplikasi web manajemen*, diakses melalui peramban dengan akun admin.
+ *Aplikasi _desktop_ Emergency Code*, dijalankan pada komputer Windows yang dilengkapi
  mikrofon dan pengeras suara.
+ *Layanan REST API*, diuji langsung menggunakan Bruno untuk memeriksa respons dan kode
  status setiap _endpoint_ @bruno-docs.
+ *Basis data*, diperiksa menggunakan HeidiSQL dan DBeaver untuk memastikan data
  tersimpan pada tabel yang sesuai @heidisql-docs @dbeaver-docs.

Pengujian dilakukan dengan beberapa akun yang mewakili peran berbeda, yaitu dokter,
perawat, petugas, dan admin, agar pembatasan hak akses dapat diamati pada setiap peran.

== Kriteria Pengujian

Penilaian atas pencapaian tujuan pengujian memperhatikan kriteria berikut.

+ Setiap kebutuhan fungsional pada Bab IV dapat dijalankan sesuai skenario dan
  menghasilkan keluaran yang diharapkan.
+ Menu, tab, dan operasi hanya tersedia bagi pengguna yang memiliki izin atau peran
  yang sesuai, dan layanan API menolak permintaan tanpa kewenangan dengan kode `403`.
+ Masukan yang tidak valid ditolak dengan pesan yang jelas tanpa menyimpan data
  sebagian.
+ Data yang ditulis melalui Hasta Khanza tersimpan pada tabel SIMRS Khanza dan tabel
  tambahan yang sesuai dengan rancangan basis data.
+ Kode darurat dan notifikasi diterima oleh pengguna yang dituju pada aplikasi _mobile_
  dan aplikasi _desktop_.
+ Aplikasi _mobile_ berjalan pada Android maupun Flutter Web, termasuk perekaman dan
  pemutaran suara serta pemuatan gambar.

== Skenario Pengujian

Skenario pengujian disusun per komponen mengikuti kebutuhan fungsional pada Bab IV.
Setiap skenario mencakup kondisi normal dan, bila relevan, kondisi masukan yang tidak
valid atau pengguna yang tidak berwenang.

=== Pengujian Komponen Pemeriksaan Pasien

#skenario([Skenario Pengujian Komponen Pemeriksaan Pasien],
  [1.], [Membuka daftar pasien dengan kata kunci, rentang tanggal, dan jenis
    pelayanan.], [Daftar pasien tampil sesuai penyaring beserta paginasi.],
    [Berhasil],
  [2.], [Dokter dan perawat membuka daftar pasien.], [Dokter hanya melihat pasien
    yang ditanganinya, sedangkan perawat melihat seluruh pasien.], [Berhasil],
  [3.], [Mengisi formulir pemeriksaan rawat jalan dengan kolom wajib lengkap.],
    [Pemeriksaan tersimpan pada `pemeriksaan_ralan` dengan pemeriksa sesuai akun yang
    login.], [Berhasil],
  [4.], [Mengisi formulir pemeriksaan pada pasien rawat inap.], [Pemeriksaan
    tersimpan pada `pemeriksaan_ranap`.], [Berhasil],
  [5.], [Menyimpan formulir dengan kolom wajib kosong.], [Penyimpanan ditolak dan
    pesan validasi ditampilkan.], [Berhasil],
  [6.], [Membuka riwayat pemeriksaan pasien.], [Riwayat seluruh kunjungan rawat jalan
    dan rawat inap tampil berurutan dari yang terbaru.], [Berhasil],
)

=== Pengujian Komponen Instalasi Gawat Darurat

#skenario([Skenario Pengujian Komponen Instalasi Gawat Darurat],
  [1.], [Membuka daftar dan detail pasien IGD.], [Identitas pasien serta ringkasan
    kajian medis, triase, dan kajian keperawatan tampil.], [Berhasil],
  [2.], [Menyimpan triase primer dengan pilihan skala 1 dan 2.], [Triase tersimpan
    pada tabel induk, tabel primer, dan tabel detail skala.], [Berhasil],
  [3.], [Menyimpan triase sekunder dengan pilihan skala 3 sampai 5.], [Triase sekunder
    tersimpan tanpa menghapus data triase primer.], [Berhasil],
  [4.], [Mengirim pilihan skala yang bukan milik jenis triase yang dipilih.],
    [Permintaan ditolak sebagai kesalahan validasi.], [Berhasil],
  [5.], [Mengisi kajian keperawatan beserta penilaian nyeri dan risiko jatuh.],
    [Kajian tersimpan, hasil risiko jatuh terhitung otomatis, serta daftar masalah dan
    rencana tersimpan.], [Berhasil],
  [6.], [Akun admin yang bukan tenaga medis mencoba menyimpan triase.], [Layanan API
    menolak dengan kode `403`.], [Berhasil],
)

=== Pengujian Komponen Tindakan Rawat Jalan

#skenario([Skenario Pengujian Komponen Tindakan Rawat Jalan],
  [1.], [Membuka menu Tindakan dan memilih kategori Rawat Jalan.], [Hanya kategori
    yang diizinkan tampil, dan daftar pasien berisi pasien rawat jalan.], [Berhasil],
  [2.], [Membuka formulir tindakan dokter.], [Master tindakan tampil sebagai daftar
    centang, hanya berisi tindakan aktif yang bertarif.], [Berhasil],
  [3.], [Dokter mencentang beberapa tindakan lalu menyimpan.], [Setiap tindakan
    tersimpan sebagai satu baris pada `rawat_jl_dr` dengan tarif dari master.],
    [Berhasil],
  [4.], [Menyimpan tindakan dokter dan petugas dengan memilih pihak pendamping.],
    [Tindakan tersimpan pada `rawat_jl_drpr` dengan identitas dokter dan petugas yang
    benar.], [Berhasil],
  [5.], [Mengubah tanggal dan jam tindakan, lalu menghapus tindakan dari riwayat.],
    [Perubahan dan penghapusan tersimpan, dan riwayat diperbarui.], [Berhasil],
  [6.], [Pengguna tanpa izin pembuatan membuka formulir.], [Tab formulir tidak tampil,
    dan permintaan langsung ke layanan API ditolak dengan kode `403`.], [Berhasil],
)

=== Pengujian Komponen Aplikasi Desktop Emergency Code

#skenario([Skenario Pengujian Komponen Aplikasi Desktop Emergency Code],
  [1.], [Login dengan akun Hasta Khanza setelah mengisi alamat layanan API.], [Login
    berhasil dan _polling_ dapat dimulai.], [Berhasil],
  [2.], [Mengirim Code RED dengan lokasi, penanda simulasi, dan rekaman suara.],
    [Kode darurat tersimpan dan diterima oleh aplikasi _mobile_ beserta rekamannya.],
    [Berhasil],
  [3.], [Menerima kode darurat dari pengguna lain saat jendela aplikasi diperkecil.],
    [Alarm berbunyi dan _popup_ darurat tampil.], [Berhasil],
  [4.], [Mengirim kode darurat dari akun sendiri.], [Pengirim tidak menerima alarm
    untuk kode daruratnya sendiri.], [Berhasil],
  [5.], [Memutar _voice note_ pada _popup_ darurat.], [Rekaman terputar dan alarm
    ditangguhkan selama pemutaran.], [Berhasil],
  [6.], [Mengubah status kode darurat oleh pengguna berwenang dan tidak berwenang.],
    [Status berubah bagi pengguna berwenang, sedangkan pengguna tidak berwenang
    menerima pesan penolakan pada bilah status.], [Berhasil],
)

#gambar("../assets/brand/BAB-6/desktop-uji-1.png",
  caption: [Hasil Pengujian Login dan Penerimaan Kode Darurat pada Aplikasi Desktop],
  width: 90%)

#gambar("../assets/brand/BAB-6/desktop-uji-2.png",
  caption: [Hasil Pengujian Popup Darurat dan Penanda Simulasi], width: 100%)

#gambar("../assets/brand/BAB-6/desktop-uji-3.png",
  caption: [Hasil Pengujian Penolakan Perubahan Status oleh Pengguna Tidak Berwenang],
  width: 100%)

#gambar("../assets/brand/BAB-6/desktop-uji-4.png",
  caption: [Hasil Pengujian Alarm Kode Darurat pada Aplikasi Desktop], width: 90%)

=== Pengujian Komponen Autentikasi dan Halaman Pengguna

#skenario([Skenario Pengujian Komponen Autentikasi dan Halaman Pengguna],
  [1.], [Login dengan email dan kata sandi yang benar.], [Pengguna masuk ke beranda
    dan token tersimpan.], [Berhasil],
  [2.], [Login dengan kata sandi yang salah.], [Pesan kegagalan tampil dan pengguna
    tetap berada di halaman login.], [Berhasil],
  [3.], [Login ulang pada perangkat yang sama setelah token FCM berubah.], [Baris
    `device_tokens` milik perangkat diperbarui tanpa menambah baris baru.],
    [Berhasil],
  [4.], [Membuka halaman profil.], [Nama, email, dan peran pengguna tampil.],
    [Berhasil],
  [5.], [Menekan tombol keluar.], [Token dihapus dan pengguna kembali ke halaman
    login.], [Berhasil],
)

=== Pengujian Komponen Kode Darurat pada Aplikasi Mobile

#skenario([Skenario Pengujian Komponen Kode Darurat pada Aplikasi Mobile],
  [1.], [Mengirim Code RED dengan unit, koordinat GPS, dan rekaman suara dari
    Android.], [Alert berstatus AKTIF tersimpan, notifikasi diterima perangkat lain,
    dan log pengiriman tercatat SENT.], [Berhasil],
  [2.], [Mengirim Code BLUE dari Flutter Web dengan rekaman suara.], [Alert tersimpan
    dan rekaman dapat diputar oleh penerima.], [Berhasil],
  [3.], [Mengirim kode darurat ketika izin lokasi ditolak.], [Kolom koordinat berisi
    keterangan penolakan izin dan kode darurat tetap terkirim.], [Berhasil],
  [4.], [Mengirim formulir tanpa mengisi unit kejadian.], [Pengiriman ditolak dengan
    pesan agar unit diisi.], [Berhasil],
  [5.], [Mengirim kode darurat dengan penanda simulasi aktif.], [Kode darurat ditandai
    sebagai simulasi pada banner dan pada web manajemen.], [Berhasil],
  [6.], [Membuka detail kode darurat pada web manajemen.], [Unit, koordinat, pelapor,
    status, penanda simulasi, dan pemutar rekaman tampil.], [Berhasil],
)

=== Pengujian Komponen Notifikasi Kustom dan Kotak Masuk

#skenario([Skenario Pengujian Komponen Notifikasi Kustom dan Kotak Masuk],
  [1.], [Admin mengirim notifikasi kustom kepada satu pengguna.], [Notifikasi diterima
    perangkat pengguna tersebut dan riwayat berstatus `sent`.], [Berhasil],
  [2.], [Admin mengirim notifikasi kustom kepada satu peran.], [Seluruh pengguna
    dengan peran tersebut yang memiliki perangkat aktif menerima notifikasi.],
    [Berhasil],
  [3.], [Admin mengirim notifikasi kepada target tanpa perangkat aktif.], [Riwayat
    berstatus `failed` dan admin menerima pesan penyebabnya.], [Berhasil],
  [4.], [Menerima notifikasi kustom saat aplikasi sedang dibuka.], [Banner biru tampil
    dan tetap ada sampai diketuk atau ditutup.], [Berhasil],
  [5.], [Membuka kartu notifikasi yang belum dibaca, lalu menandai semua sebagai
    dibaca.], [Status berubah menjadi dibaca dan jumlah belum dibaca berkurang.],
    [Berhasil],
  [6.], [Mengubah status kode darurat yang sudah masuk ke kotak masuk.], [Status pada
    kartu kotak masuk ikut diperbarui.], [Berhasil],
)

=== Pengujian Komponen Blog

#skenario([Skenario Pengujian Komponen Blog],
  [1.], [Admin membuat artikel berstatus `draft` beserta _thumbnail_ dan gambar di
    dalam isi.], [Artikel tersimpan dan belum tampil pada aplikasi _mobile_.],
    [Berhasil],
  [2.], [Admin menerbitkan artikel.], [Artikel tampil pada aplikasi _mobile_ dan
    tanggal terbit terisi.], [Berhasil],
  [3.], [Admin menyunting artikel yang sudah terbit.], [Isi artikel berubah tanpa
    mengubah tanggal terbit.], [Berhasil],
  [4.], [Membuka detail artikel pada Android dan Flutter Web.], [Isi artikel beserta
    gambar dan media tampil.], [Berhasil],
  [5.], [Admin menghapus artikel.], [Artikel hilang dari daftar pada web manajemen dan
    aplikasi _mobile_.], [Berhasil],
)

#gambar("../assets/brand/BAB-6/blog-1-adminmembuatblog.png",
  caption: [Hasil Pengujian Pengelolaan Blog pada Web Manajemen], width: 100%)

#gambar("../assets/brand/BAB-6/blog-2-usermelihatblog.png",
  caption: [Hasil Pengujian Tampilan Blog pada Aplikasi _Mobile_], width: 95%)

=== Pengujian Komponen Laporan dan Permintaan

#skenario([Skenario Pengujian Komponen Laporan dan Permintaan],
  [1.], [Admin mencatat laporan atas nama pengguna beserta tangkapan layar dan tanggal
    laporan.], [Laporan tersimpan dengan tanggal yang dipilih dan tangkapan layar dapat
    dibuka.], [Berhasil],
  [2.], [Menyaring laporan berdasarkan jenis dan status.], [Daftar hanya berisi laporan
    yang sesuai penyaring.], [Berhasil],
  [3.], [Admin mengubah status laporan.], [Status laporan berubah sesuai pilihan.],
    [Berhasil],
  [4.], [Admin menghapus laporan.], [Laporan terhapus beserta berkas tangkapan layar
    yang tersimpan di server.], [Berhasil],
  [5.], [Pengguna tanpa izin `update-report-request` mengubah status.], [Layanan API
    menolak dengan kode `403`.], [Berhasil],
)

#gambar("../assets/brand/BAB-6/uji-aduan-req.png",
  caption: [Hasil Pengujian Aduan dan Request Fitur pada Aplikasi _Mobile_], width: 42%)

=== Pengujian Komponen Manajemen Hak Akses dan Pemetaan Akun Khanza

#skenario([Skenario Pengujian Komponen Manajemen Hak Akses dan Pemetaan Akun Khanza],
  [1.], [Admin membuat peran baru dan memilih izin per kategori.], [Peran tersimpan
    beserta izin yang dipilih.], [Berhasil],
  [2.], [Membuka daftar pengguna yang memiliki peran.], [Izin yang berasal dari peran
    ikut tampil pada daftar izin pengguna.], [Berhasil],
  [3.], [Admin mencari dokter berdasarkan nama lalu memetakannya ke sebuah akun.],
    [Pemetaan tersimpan terenkripsi dan peran dokter ditambahkan otomatis.],
    [Berhasil],
  [4.], [Admin mengganti pemetaan akun ke NIP petugas berjabatan perawat.], [Peran
    dokter dicabut, peran petugas dan perawat ditambahkan, dan peran admin tidak
    berubah.], [Berhasil],
  [5.], [Akun dokter yang sudah dipetakan membuka daftar pasien pemeriksaan.], [Hanya
    pasien milik dokter tersebut yang tampil.], [Berhasil],
  [6.], [Menjalankan _seeder_ izin lebih dari satu kali.], [Tidak terjadi duplikasi
    izin.], [Berhasil],
)

=== Pengujian Komponen Tindakan Rawat Inap

#skenario([Skenario Pengujian Komponen Tindakan Rawat Inap],
  [1.], [Membuka daftar pasien rawat inap dan mencari pasien.], [Hanya pasien berstatus
    rawat inap yang tampil, beserta paginasi dan pencarian.], [Berhasil],
  [2.], [Membuka tindakan pasien dengan akun dokter dan akun perawat.], [Tab yang
    tampil sesuai peran masing-masing pengguna.], [Berhasil],
  [3.], [Membuka formulir lalu memilih jam secara manual dan kembali ke jam
    otomatis.], [Jam berjalan berhenti saat jam manual dipilih dan berjalan kembali
    saat dikembalikan ke otomatis.], [Berhasil],
  [4.], [Menyimpan tindakan rawat inap.], [Tindakan tersimpan pada tabel
    `rawat_inap_*` yang sesuai jenis formulir.], [Berhasil],
  [5.], [Pengguna yang hanya memiliki salah satu izin baca membuka master tindakan.],
    [Master tindakan berhasil dimuat.], [Berhasil],
  [6.], [Membuka tombol pintasan Tindakan Ranap dari daftar pasien umum.], [Tombol
    hanya tampil pada pasien rawat inap dan membuka layar tindakan pasien tersebut.],
    [Berhasil],
)

== Evaluasi Pengujian

Seluruh 63 skenario pengujian pada sebelas komponen memberikan hasil sesuai dengan yang
diharapkan. Rekapitulasi hasil pengujian per komponen ditunjukkan pada tabel berikut.

#allow-table-break[
  #figure(
    caption: [Rekapitulasi Hasil Pengujian per Komponen],
    table(
      columns: (0.8cm, 1fr, 2.2cm, 2.2cm),
      align: (center, left, center, center),
      table.header([*No*], [*Komponen*], [*Skenario*], [*Berhasil*]),
      [1.], [Pemeriksaan Pasien], [6], [6],
      [2.], [Instalasi Gawat Darurat], [6], [6],
      [3.], [Tindakan Rawat Jalan], [6], [6],
      [4.], [Aplikasi Desktop Emergency Code], [6], [6],
      [5.], [Autentikasi dan Halaman Pengguna], [5], [5],
      [6.], [Kode Darurat pada Aplikasi _Mobile_], [6], [6],
      [7.], [Notifikasi Kustom dan Kotak Masuk], [6], [6],
      [8.], [Blog], [5], [5],
      [9.], [Laporan dan Permintaan], [5], [5],
      [10.], [Manajemen Hak Akses dan Pemetaan Akun Khanza], [6], [6],
      [11.], [Tindakan Rawat Inap], [6], [6],
      table.cell(colspan: 2)[*Total*], [*63*], [*63*],
    ),
  )
]

Berdasarkan hasil tersebut, ketercapaian setiap kriteria pengujian ditunjukkan pada tabel
berikut.

#allow-table-break[
  #figure(
    caption: [Hasil Evaluasi Pengujian],
    table(
      columns: (1fr, 2.4cm),
      align: (left, center + horizon),
      table.header([*Kriteria Pengujian*], [*Hasil Pengujian*]),
      [Setiap kebutuhan fungsional dapat dijalankan sesuai skenario.], [Terpenuhi],
      [Menu, tab, dan operasi dibatasi sesuai izin atau peran, dan permintaan tanpa
        kewenangan ditolak dengan kode `403`.], [Terpenuhi],
      [Masukan yang tidak valid ditolak dengan pesan yang jelas.], [Terpenuhi],
      [Data tersimpan pada tabel SIMRS Khanza dan tabel tambahan yang sesuai.],
        [Terpenuhi],
      [Kode darurat dan notifikasi diterima oleh pengguna yang dituju.], [Terpenuhi],
      [Aplikasi _mobile_ berjalan pada Android dan Flutter Web.], [Terpenuhi],
    ),
  )
]

Selama pengujian berlangsung, beberapa kesalahan sempat ditemukan dan diperbaiki
sebelum skenario dinyatakan berhasil. Contohnya adalah penolakan seluruh permintaan
pada _endpoint_ master tindakan rawat inap karena penulisan beberapa izin dalam satu
parameter _middleware_, token perangkat yang tercatat ganda setiap kali token FCM
berubah, serta gambar artikel dan rekaman suara yang gagal dimuat pada Flutter Web karena
header CORS. Perbaikan atas kesalahan tersebut telah diuraikan pada Bab V.
