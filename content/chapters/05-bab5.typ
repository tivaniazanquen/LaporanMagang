// ============================================================
// BAB V IMPLEMENTASI SISTEM
// Potongan kode dibungkus #kode-sumber() agar otomatis masuk
// DAFTAR KODE SUMBER. Sumber: hasta-khanza-mobile,
// hasta-khanza-api-v1, hasta-khanza-management,
// hasta-khanza-red-blue-code-desktop.
// Kutipan diringkas: hanya bagian berisi keputusan inti yang
// ditampilkan, baris panjang dipecah di titik potong yang sah.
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

= IMPLEMENTASI SISTEM

Tahap implementasi merupakan penerjemahan hasil analisis dan perancangan pada Bab IV
menjadi kode program yang dapat dijalankan. Implementasi yang diuraikan pada bab ini
mencakup sebelas komponen Aplikasi Hasta Khanza. Empat komponen pertama adalah Komponen
Pemeriksaan Pasien, Komponen Instalasi Gawat Darurat, Komponen Tindakan Rawat Jalan, dan
Komponen Aplikasi Desktop Emergency Code. Tujuh komponen berikutnya adalah Komponen
Autentikasi dan Halaman Pengguna, Komponen Kode Darurat pada Aplikasi _Mobile_,
Komponen Notifikasi Kustom dan Kotak Masuk, Komponen Blog, Komponen Laporan dan
Permintaan, Komponen Manajemen Hak Akses dan Pemetaan Akun Khanza, serta Komponen
Tindakan Rawat Inap.

Komponen pemeriksaan, IGD, dan tindakan tersusun atas dua lapisan yang saling berpasangan. Lapisan
pertama adalah aplikasi _mobile_ berbasis Flutter pada repositori
`hasta-khanza-mobile` yang bertanggung jawab atas antarmuka, pengelolaan status,
penyusunan _payload_ permintaan, serta penyaringan menu berdasarkan hak akses pengguna
@windmill-flutter. Lapisan kedua adalah layanan REST API berbasis Laravel pada
repositori `hasta-khanza-api-v1` yang bertanggung jawab atas otorisasi, validasi
masukan, serta pembacaan dan penulisan data pada basis data SIMRS Khanza
@stauffer-laravel @yaski-khanza.

Komponen keempat berdiri sebagai klien tersendiri. Aplikasi Desktop Emergency Code
dibangun dengan C\# dan WinForms pada repositori `hasta-khanza-red-blue-code-desktop`,
mengirim kode darurat RED dan BLUE ke layanan API, lalu menerima kode darurat dari
pengguna lain melalui _polling_ REST API berkala tanpa Firebase Cloud Messaging
@csharp-docs. Dengan cara ini aplikasi _desktop_ tetap dapat menerima peringatan pada
jaringan lokal rumah sakit tanpa konfigurasi _push notification_ @loreto-polling.

Sebagian komponen juga memiliki lapisan ketiga, yaitu aplikasi web manajemen berbasis
Laravel pada repositori `hasta-khanza-management`. Aplikasi web ini tidak menyimpan
data operasional pada basis data sendiri. Seluruh halaman admin membaca dan mengirim
data melalui kelas `KhanzaApiClient`, yang memanggil layanan API dengan token admin yang
tersimpan pada sesi, sehingga aturan validasi dan hak akses tetap diputuskan oleh
layanan API yang sama.

Pemisahan tanggung jawab tersebut konsisten pada seluruh komponen. Aplikasi _mobile_,
aplikasi web manajemen, maupun aplikasi _desktop_ tidak pernah menulis langsung ke basis
data Khanza,
melainkan melalui _endpoint_ yang sama dan sudah dilindungi _middleware_ autentikasi
serta otorisasi. Sebaliknya, layanan API tidak menyimpan aturan tampilan, sehingga
penyembunyian menu di sisi klien bersifat kosmetik dan bukan pengaman utama. Pengaman
utama tetap berada di server, sesuai prinsip _Role-Based Access Control_ (RBAC) yang
memisahkan peran pengguna dan izin akses terhadap sumber daya @ferraiolo-rbac.

Karena jumlah potongan kode pada bab ini dibatasi, setiap blok hanya memuat bagian yang
mengandung keputusan inti. Bagian yang bersifat rutin, seperti penanganan galat,
penyusunan tata letak antarmuka, dan pengulangan pola yang sama, dijelaskan pada narasi
beserta nama berkas dan metode aslinya.

Sub-komponen tiap komponen yang dibahas pada bab ini dirangkum pada tabel berikut.

#allow-table-break[
  #figure(
    caption: [Pemetaan Komponen dan Sub-komponen yang Diimplementasikan],
    table(
      columns: (0.7cm, 1fr, 1.8fr),
      align: (center + horizon, left + horizon, left),
      table.header([*No*], [*Komponen*], [*Sub-komponen*]),
      [1], table.cell(rowspan: 4)[Pemeriksaan Pasien], [Daftar pasien pemeriksaan],
      [2], [Formulir pemeriksaan],
      [3], [Riwayat pemeriksaan pasien],
      [4], [Kendali akses (RBAC)],
      [5], table.cell(rowspan: 4)[Instalasi Gawat Darurat], [Daftar dan detail pasien IGD],
      [6], [Triase IGD],
      [7], [Kajian keperawatan IGD],
      [8], [Kendali akses (RBAC)],
      [9], table.cell(rowspan: 4)[Tindakan Rawat Jalan], [Navigasi kategori dan daftar pasien],
      [10], [Formulir tindakan berbasis checklist],
      [11], [Riwayat dan pemeliharaan tindakan],
      [12], [Kendali akses (RBAC)],
      [13], table.cell(rowspan: 9)[Aplikasi Desktop Emergency Code], [Konfigurasi koneksi API dan autentikasi],
      [14], [Penentuan jenis kode dan penanda simulasi],
      [15], [Pengiriman kode darurat],
      [16], [Polling penerimaan notifikasi],
      [17], [Penentuan penerima dan aksi status],
      [18], [Alarm dan popup darurat],
      [19], [Perekaman dan pemutaran voice note],
      [20], [Pencatatan log dan ketahanan galat],
      [21], [Kendali akses (RBAC)],
      [22], table.cell(rowspan: 3)[Autentikasi dan Halaman Pengguna], [Login dan penyimpanan token],
      [23], [Registrasi token perangkat],
      [24], [Beranda dan profil pengguna],
      [25], table.cell(rowspan: 4)[Kode Darurat pada Aplikasi _Mobile_], [Formulir aktivasi dan penanda simulasi],
      [26], [Perekaman voice note lintas platform],
      [27], [Penyimpanan alert dan log pengiriman],
      [28], [Pemantauan kode darurat pada web manajemen],
      [29], table.cell(rowspan: 4)[Notifikasi Kustom dan Kotak Masuk], [Pengiriman notifikasi kustom],
      [30], [Kotak masuk notifikasi terpadu],
      [31], [Banner notifikasi kustom],
      [32], [Halaman notifikasi aplikasi _mobile_],
      [33], table.cell(rowspan: 3)[Blog], [Layanan API blog],
      [34], [Pengelolaan blog pada web manajemen],
      [35], [Tampilan blog pada aplikasi _mobile_],
      [36], table.cell(rowspan: 2)[Laporan dan Permintaan], [Layanan API laporan dan permintaan],
      [37], [Pengelolaan laporan pada web manajemen],
      [38], table.cell(rowspan: 4)[Manajemen Hak Akses dan Pemetaan Akun Khanza], [Izin efektif dan katalog izin],
      [39], [Halaman manajemen pengguna dan peran],
      [40], [Koneksi basis data Khanza dan pemetaan akun],
      [41], [Sinkronisasi peran otomatis],
      [42], table.cell(rowspan: 3)[Tindakan Rawat Inap], [Daftar pasien rawat inap],
      [43], [Tab formulir dan jam rawat],
      [44], [Penjaga izin majemuk],
    ),
  )
]

== Komponen Pemeriksaan Pasien

Komponen Pemeriksaan Pasien diakses melalui kartu menu Pemeriksaan pada grid fitur
halaman utama. Kartu tersebut hanya ditampilkan apabila pengguna memiliki izin
`read-doctor-patient` atau memiliki peran dokter maupun perawat. Komponen ini menangani
pencatatan hasil pemeriksaan dokter pada satu nomor rawat, baik untuk registrasi rawat
jalan maupun rawat inap, sekaligus menampilkan riwayat pemeriksaan seluruh kunjungan
pasien. Komponen ini terdiri atas empat sub-komponen, yaitu daftar pasien, formulir
pemeriksaan, riwayat pemeriksaan pasien, dan kendali akses.

=== Sub-komponen Daftar Pasien Pemeriksaan

Daftar pasien dimuat dari `GET /api/v1/dokter-patients` dengan parameter halaman, kata
kunci, rentang tanggal, dan jenis pelayanan. Pemuatan dilakukan oleh `_loadPage` pada
`pemeriksaan_ranap.dart`; pencarian ditahan 400 milidetik sebelum dikirim, dan hasilnya
disimpan sebagai `PaginatedResponse` untuk mengisi bilah paginasi.

#kode-sumber(caption: [Pemuatan Daftar Pasien Pemeriksaan], ```dart
Future<void> _loadPage(int page) async {
  final result = await ApiService
      .fetchDokterPatients(
    page: page,
    search: _activeSearch,
    tglDari: _dateRange?.dari,
    tglSampai: _dateRange?.sampai,
    statusLanjut: _statusLanjut,
  );
  setState(() {
    _patients = result.data;
    _total = result.total;
  });
}
```)

Pada layanan API, `DokterPatientController::index` menyusun kueri ke `reg_periksa`,
`pasien`, `dokter`, dan `penjab`, melakukan _left join_ ke tabel pemeriksaan untuk
mengambil baris terakhir, lalu memfilter data memakai klausa `when` berantai untuk
cakupan aktor, rentang tanggal, jenis pelayanan, dan kata kunci. Karena satu nomor
rawat dapat memiliki banyak baris pemeriksaan, sub-kueri pemeriksaan terakhir dipakai
agar kartu pasien hanya menampilkan kondisi klinis terbaru.

=== Sub-komponen Formulir Pemeriksaan

Formulir dibagi menjadi kelompok klinis dan kelompok tanda vital. Tujuh kolom bertanda
wajib pada basis data divalidasi lebih dahulu di sisi klien, lalu diulang di sisi
server. Kolom opsional hanya dikirim apabila terisi.

#kode-sumber(caption: [Penyusunan Payload Formulir Pemeriksaan], ```dart
final fields = <String, String>{
  // wajib (NOT NULL)
  'penilaian': _penilaianController.text.trim(),
  'rtl': _rtlController.text.trim(),
  'instruksi': _instruksiController.text.trim(),
  'tensi': _tensiController.text.trim(),
  'spo2': _spo2Controller.text.trim(),
  'kesadaran': _kesadaran,
  // dikirim hanya bila terisi
  if (_keluhanController.text.trim().isNotEmpty)
    'keluhan': _keluhanController.text.trim(),
};

await ApiService.createPemeriksaan(
  noRawat: widget.noRawat, fields: fields);
```)

Server menentukan tabel tujuan dari kolom `status_lanjut`: rawat inap ditulis ke
`pemeriksaan_ranap`, rawat jalan ke `pemeriksaan_ralan`. Identitas pemeriksa diambil
dari aktor yang sudah dipetakan ke data Khanza, bukan dari masukan pengguna, dan
pelanggaran kunci utama gabungan diterjemahkan menjadi pesan yang dapat dipahami
pengguna.

=== Sub-komponen Riwayat Pemeriksaan Pasien

Riwayat ditampilkan per pasien, bukan per nomor rawat, sehingga seluruh kunjungan dapat
dibaca dalam satu layar. Layanan API menyusun dua kueri yang identik susunannya lalu
gabungkan dengan `unionAll`; kolom `status_lanjut` ditanam sebagai nilai literal karena
tidak diambil dari tabel registrasi.

#kode-sumber(caption: [Penggabungan Riwayat Rawat Jalan dan Rawat Inap], ```php
$historyRalan = $connection
    ->table('pemeriksaan_ralan as pr')
    ->join('reg_periksa as r', 'pr.no_rawat',
        '=', 'r.no_rawat')
    ->select([
        'pr.no_rawat', 'pr.tgl_perawatan',
        'pr.jam_rawat', 'pr.kesadaran',
        DB::raw("'Ralan' as status_lanjut"),
    ]);

$history = $historyRalan
    ->unionAll($historyRanap)
    ->orderByDesc('tgl_perawatan')
    ->orderByDesc('jam_rawat')
    ->get();
```)

Penggabungan dilakukan pada tingkat kueri agar pengurutan kronologis berlaku untuk
seluruh data tanpa pengurutan ulang di sisi aplikasi. Daftar kolom pada kutipan
dipangkas; potongan asli memuat seluruh kolom klinis dan tanda vital.

=== Sub-komponen Kendali Akses (RBAC) Pemeriksaan Pasien

Ada tiga lapis kendali akses. Lapis pertama adalah _middleware_ rute
`permission:read-doctor-patient` dan `permission:create-doctor-patient`. Lapis kedua
adalah penentuan cakupan data melalui `KhanzaActor`. Lapis ketiga adalah penyaringan
tampilan pada aplikasi _mobile_ yang bersifat _fail-open_, sehingga penolakan tetap
diputuskan server.

#kode-sumber(caption: [Penentuan Cakupan Aktor Pemeriksaan], ```php
$dokter = $resolver->resolveDokter($user);
$perawat = $resolver->resolvePerawat($user);

$perawatScope = $user->hasRole('perawat')
    && $perawat !== null;

if (! $perawatScope && $dokter === null) {
    return null;
}

return new self(
    $dokter ?? new \stdClass,
    $perawat ?? new \stdClass,
    $perawatScope,
);
```)

Perawat memperoleh cakupan seluruh pasien, sedangkan dokter dibatasi pada registrasi
dengan `kd_dokter` miliknya. Cakupan tidak pernah diambil dari parameter yang dikirim
klien. Matriks izin komponen ini adalah sebagai berikut.

#allow-table-break[
  #figure(
    caption: [Matriks Izin Akses Komponen Pemeriksaan Pasien],
    table(
      columns: (1.4fr, 1.5fr, 1fr),
      align: (left, left, left),
      table.header([*Operasi*], [*Izin*], [*Penerima*]),
      [Lihat daftar dan detail], [`read-doctor-patient`], [dokter, perawat],
      [Lihat riwayat pemeriksaan], [`read-doctor-patient`], [dokter, perawat],
      [Buat pemeriksaan], [`create-doctor-patient`], [dokter, perawat],
    ),
  )
]

== Komponen Instalasi Gawat Darurat

Komponen Instalasi Gawat Darurat diakses melalui kartu menu IGD dan terdiri atas dua
layar, yaitu daftar pasien IGD dan detail pasien IGD. Layar detail menjadi tempat
berkumpulnya tiga formulir klinis, yaitu kajian medis, kajian keperawatan, dan triase.
Pembahasan difokuskan pada triase dan kajian keperawatan. Komponen ini terdiri atas
empat sub-komponen, yaitu daftar dan detail pasien IGD, triase, kajian keperawatan,
serta kendali akses.

=== Sub-komponen Daftar dan Detail Pasien IGD

Daftar pasien IGD dimuat dengan paginasi dan kata kunci melalui `GET /api/v1/igd`,
kemudian diarahkan ke layar detail berdasarkan nomor rawat. Layar detail memuat
identitas pasien, ringkasan kajian medis, ringkasan triase, dan ringkasan kajian
keperawatan. Kode `401` dan `403` diperlakukan sama, yaitu penolakan akses, sedangkan
kode lain dilaporkan sebagai kegagalan pemuatan beserta kode HTTP agar dapat
ditelusuri. Pola ini dipakai pada seluruh metode layanan API.

#gambar("../assets/brand/BAB-5/igd-detailpasien.png",
  caption: [Daftar Pasien IGD dan Detail Pasien IGD], width: 90%)

=== Sub-komponen Triase IGD

Triase disimpan pada satu record per kunjungan yang tersebar pada beberapa tabel, yaitu
`data_triase_igd` sebagai induk, `data_triase_igdprimer` dan `data_triase_igdsekunder`
sebagai dua jenis, serta lima tabel detail skala. Triase primer hanya memiliki skala 1
dan 2, sedangkan triase sekunder hanya skala 3 sampai 5, sama seperti dua tab pada form
desktop Khanza. Aturan pembagian level tersebut menjadi satu-satunya sumber kebenaran
pada kedua sisi.

#kode-sumber(caption: [Pembagian Level Skala Triase], ```php
public const JENIS_LEVELS = [
    'primer' => [1, 2],
    'sekunder' => [3, 4, 5],
];

public const SKALA_LABEL = [
    1 => 'Immediate / Segera',
    2 => 'Emergent / Gawat Darurat',
    3 => 'Urgent / Mendesak',
];
```)

Label skala ditanam statis karena tabel `master_triase_skala3` memuat dua baris
_assessment_ sehingga labelnya tidak dapat disimpulkan otomatis. Pada formulir,
pemilihan jenis mengubah daftar nilai `plan` yang sah sekaligus level skala yang boleh
diisi, dan level milik jenis lain dikirim kosong.

#gambar("../assets/brand/BAB-5/igd-triase-1.png",
  caption: [Formulir Triase IGD beserta Pemilihan Jenis Triase], width: 95%)

#kode-sumber(caption: [Penyusunan Payload Triase per Jenis], ```dart
final levels = skalaLevelsForJenis(_jenis);

for (final level in TriaseIgdMasters.skalaLevels) {
  final kodes = levels.contains(level)
      ? (_skala[level] ?? <String>{}).toList()
      : <String>[];
  payload['kode_skala$level'] = kodes;
}

if (_jenis == jenisPrimer) {
  payload['anamnesa_singkat'] = '';
} else {
  payload['keluhan_utama'] = '';
}
```)

Server menegakkan aturan yang sama dengan dua tambahan. Kolom bertipe enum dan NOT NULL
diisi nilai awal pada `prepareForValidation` agar kiriman parsial tidak memicu galat
basis data, sedangkan level skala milik jenis lain ditolak sebagai kesalahan validasi.
Penyimpanan dilakukan dalam satu transaksi, dan hanya level milik jenis yang dikirim
yang disinkronkan sehingga menyimpan satu jenis tidak menghapus jenis lainnya.

#gambar("../assets/brand/BAB-5/igd-triase-2.png",
  caption: [Pemeriksaan Skala Triase dan Waktu Pemeriksaan], width: 80%)

#kode-sumber(caption: [Penyimpanan Triase dan Sinkronisasi Skala], ```php
$this->db()->transaction(function () use (
    $noRawat, $mainRow, $jenisTable, $jenisRow,
    $skalaCodes, $levels
) {
    $this->db()->table(self::MAIN)->updateOrInsert(
        ['no_rawat' => $noRawat],
        array_merge($mainRow,
            ['no_rawat' => $noRawat]),
    );

    foreach ($levels as $level) {
        $this->syncSkala($level, $noRawat,
            $skalaCodes[$level] ?? []);
    }
});
```)

Penghapusan memakai urutan berbeda: tabel detail skala dihapus lebih dahulu karena
kunci asingnya mengarah ke `reg_periksa`, bukan ke baris induk, sehingga tidak ikut
terhapus oleh _cascade_.

=== Sub-komponen Kajian Keperawatan IGD

Kajian keperawatan disimpan pada `penilaian_awal_keperawatan_igd` dengan kunci utama
`no_rawat`, sehingga satu kunjungan hanya memiliki satu kajian. Formulirnya disusun
dalam tujuh bagian mengikuti form desktop, dan dua bagian bersifat khusus: bagian nyeri
memakai skala Wong-Baker, sedangkan bagian risiko jatuh dihitung dari tiga butir Get Up
and Go.

#kode-sumber(caption: [Perhitungan Hasil Get Up and Go dan Payload Kajian], ```dart
String _computeHasil() {
  final a = _values['berjalan_a'] == 'Ya';
  final b = _values['berjalan_b'] == 'Ya';

  if (a && b) return 'Resiko tinggi (a dan b)';
  if (a || b) return 'Resiko rendah (a/b)';
  return 'Tidak beresiko';
}

payload['hasil'] = _computeHasil();
payload['kode_masalah'] = _masalah.toList();
payload['kode_rencana'] = _rencana.toList();
```)

Nilai `hasil` dihitung dari dua butir pertama, sedangkan butir ketiga tetap disimpan
sebagai catatan. Pilihan masalah dan rencana dikirim sebagai dua larik kode terpisah.
Pada sisi server, kolom `rencana` bertipe teks NOT NULL sehingga isinya diambil dari
gabungan teks master rencana apabila petugas tidak mengetik rencana secara bebas, lalu
tabel anak disinkronkan dengan pola hapus lalu sisip.

#gambar("../assets/brand/BAB-5/igd-kajian-keperawatan-1.png",
  caption: [Formulir Kajian Keperawatan IGD bagian Riwayat dan Pemeriksaan Fisik],
  width: 95%)

#kode-sumber(caption: [Pengisian Rencana dan Sinkronisasi Tabel Anak], ```php
$row['rencana'] =
    (string) ($validated['rencana'] ?? '');

if (trim($row['rencana']) === '') {
    $row['rencana'] = $this->rencanaTextFor(
        $validated['kode_rencana'] ?? []);
}

$this->db()->table(self::MAIN)->updateOrInsert(
    ['no_rawat' => $noRawat],
    array_merge($row, ['no_rawat' => $noRawat]),
);

$this->syncChildren(self::MASALAH,
    'kode_masalah', $noRawat, $kodeMasalah);
```)

#gambar("../assets/brand/BAB-5/igd-kajian-keperawatan-2.png",
  caption: [Formulir Kajian Keperawatan IGD bagian Skala Nyeri dan Risiko Jatuh],
  width: 95%)

=== Sub-komponen Kendali Akses (RBAC) Formulir Klinis IGD

Formulir klinis IGD memakai dua tingkat otorisasi. Operasi baca memakai _middleware_
`permission-or-role` sehingga pemegang izin baca tetap dapat melihat data meskipun
baris izinnya belum ter-_seed_. Operasi tulis memakai _middleware_ `role` sehingga hanya
dokter dan perawat yang dapat mengisi formulir, karena peran admin memegang seluruh
izin namun bukan tenaga medis.

#kode-sumber(caption: [Middleware Otorisasi Berbasis Peran], ```php
public function handle(Request $request,
    Closure $next, string ...$roles): Response
{
    $user = $request->user();

    if ($user && $this->hasAnyRole($user, $roles)) {
        return $next($request);
    }

    return response()->json([
        'status' => 'error',
        'message' => 'Anda tidak memiliki '
            . 'akses untuk tindakan ini.',
    ], 403);
}
```)

Tanpa daftar peran, akses ditolak, sehingga kesalahan konfigurasi rute tidak pernah
membuka akses terlalu longgar. Selain otorisasi, kedua formulir menuliskan identitas
petugas pada kolom berbeda: triase pada `nik` yang berpasangan dengan tabel `pegawai`,
sedangkan kajian keperawatan pada `nip` yang berpasangan dengan tabel `petugas`. Kedua
nilai diisi melalui rantai cadangan berjenjang dan diverifikasi keberadaannya sebelum
dipakai, dengan kunci konfigurasi sebagai upaya terakhir. Matriks izin komponen ini
adalah sebagai berikut.

#allow-table-break[
  #figure(
    caption: [Matriks Izin Akses Komponen IGD],
    table(
      columns: (1.5fr, 1.6fr, 1fr),
      align: (left, left, left),
      table.header([*Operasi*], [*Penjaga*], [*Penerima*]),
      [Lihat daftar dan detail pasien], [`read-igd`], [pemegang izin],
      [Baca kajian keperawatan], [`read-igd-keperawatan`], [dokter, perawat],
      [Baca triase], [`read-igd-triase`], [dokter, perawat],
      [Tulis kajian keperawatan], [`role:dokter,perawat`], [dokter, perawat],
      [Tulis triase], [`role:dokter,perawat`], [dokter, perawat],
    ),
  )
]

== Komponen Tindakan Rawat Jalan

Komponen Tindakan Rawat Jalan diakses melalui kartu menu Tindakan yang menampilkan dua
pilihan kategori, yaitu Rawat Jalan dan Rawat Inap. Kedua kategori memakai widget yang
sama dan hanya berbeda pada awalan rute serta nama izin; bab ini membahas kategori rawat
jalan. Komponen ini terdiri atas empat sub-komponen, yaitu navigasi kategori dan daftar
pasien, formulir tindakan, riwayat dan pemeliharaan tindakan, serta kendali akses.

=== Sub-komponen Navigasi Kategori dan Daftar Pasien Rawat Jalan

Menu kategori hanya menampilkan pilihan yang izinnya dimiliki pengguna. Untuk kategori
rawat jalan, syaratnya adalah memiliki minimal satu izin baca dari tiga jenis formulir.
Setelah kategori dipilih, daftar pasien dimuat dengan penyaring `status_lanjut` tetap
bernilai `Ralan`, sejalan dengan pemeriksaan `assertRalan` pada layanan API. Tab
formulir disusun kondisional dari izin pembuatan dan peran pengguna.

#kode-sumber(caption: [Penyusunan Tab Formulir Berdasarkan Peran], ```dart
bool _canDokter(AuthAccess access) =>
    !access.resolved ||
    access.can(widget.kategori.createPermission(
        TindakanFormType.dokter)) ||
    access.hasRole(ApiService.dokterRole);

bool _canPetugas(AuthAccess access) =>
    !access.resolved ||
    access.can(widget.kategori.createPermission(
        TindakanFormType.petugas)) ||
    access.hasRole(ApiService.perawatRole);
```)

Tab Dokter dan Petugas terbuka bagi salah satu peran karena mempertemukan keduanya:
satu pihak login, pihak lain dipilih melalui pemilih di dalam formulir. Tab Riwayat
tampil bagi pemegang izin baca mana pun, dan isinya difilter per jenis formulir.

#gambar("../assets/brand/BAB-5/rawat-jalan.png",
  caption: [Antarmuka Tindakan Rawat Jalan], width: 90%)

=== Sub-komponen Formulir Tindakan Berbasis Checklist

Master tindakan ditampilkan sebagai daftar centang, dimuat paralel dengan pilihan pihak
pendamping. Arah pemilihan bergantung pada peran yang login: dokter memilih petugas,
petugas memilih dokter. Saat disimpan, hanya satu identitas pendamping yang dikirim,
sedangkan identitas pengguna yang login diambil server dari token.

#kode-sumber(caption: [Penyimpanan Tindakan Dokter dan Petugas], ```dart
case TindakanFormType.dokterPetugas:
  await ApiService.storeTindakanDokterPetugas(
    kategori: widget.kategori,
    noRawat: widget.noRawat,
    kdJenisPrw: _selected.toList(),
    jamRawat: jamRawat,
    nip: _loginSebagaiDokter
        ? _pickerSelected : null,
    kdDokter: _loginSebagaiDokter
        ? null : _pickerSelected,
  );
  break;
```)

Jam pelayanan diambil ketika tombol simpan ditekan, bukan saat formulir dibuka, kecuali
pengguna mengisi jam secara manual. Pada layanan API, master tindakan disaring menurut
kolom tarif yang berpasangan dengan jenis formulir, dan hanya baris bertarif lebih besar
dari nol serta berstatus aktif yang dikirim ke aplikasi.

#kode-sumber(caption: [Pemetaan Jenis Formulir ke Kolom Tarif], ```php
$type = $request->query('type', 'dokter');

$column = match ($type) {
    'petugas' => 'total_byrpr',
    'dokter-petugas' => 'total_byrdrpr',
    default => 'total_byrdr',
};

return response()->json([
    'status' => 'success',
    'data' => $this->getJenisPerawatan($column),
]);
```)

Penyimpanan dilakukan untuk setiap kode tindakan yang dicentang, dengan tarif disalin
dari master agar nilai yang tersimpan konsisten dengan tarif saat pencatatan. Seluruh
kode divalidasi lebih dahulu, sehingga tidak ada penyimpanan sebagian bila salah satu
kode tidak memiliki tarif yang sesuai.

=== Sub-komponen Riwayat dan Pemeliharaan Tindakan

Riwayat menggabungkan tiga sumber data sesuai izin baca pengguna. Setiap baris diberi
penanda jenis formulir agar aksi pemeliharaan dapat diarahkan ke endpoint yang tepat.

#kode-sumber(caption: [Penggabungan Riwayat Tiga Jenis Tindakan], ```dart
for (final type in ApiService.tindakanFormTypes) {
  if (_canRead(type.apiType)) {
    types.add(type);
    futures.add(ApiService.fetchDaftarTindakan(
      kategori: widget.kategori,
      type: type,
      noRawat: widget.noRawat,
    ));
  }
}

for (var i = 0; i < responses.length; i++) {
  for (final item in responses[i]) {
    all.add({...item,
      '_type': types[i].apiType});
  }
}
```)

Pemeliharaan dibatasi pada perubahan tanggal dan jam, karena tindakan yang sudah
tercatat tidak boleh diubah jenis maupun tarifnya. Perubahan menyertakan nilai lama
sebagai bagian identitas baris. Untuk jenis petugas dan dokter-petugas, segmen NIP ikut
menjadi bagian identitas pada rute perubahan dan penghapusan, dan nilai `affected` yang
nol diperlakukan sebagai data tidak ditemukan.

=== Sub-komponen Kendali Akses (RBAC) Tindakan Rawat Jalan

Nama izin dibentuk dari tiga bagian, yaitu aksi, awalan kategori, dan jenis formulir.
Pembentukan nama izin dipusatkan pada satu enumerasi agar aplikasi dan konfigurasi rute
tidak pernah berbeda penulisan. Operasi baca menerima salah satu dari tiga izin baca,
sedangkan operasi tulis menuntut izin yang persis sesuai jenis formulirnya. Operasi
hapus memakai izin `update` karena perubahan dan penghapusan sama-sama mengubah isi
catatan tindakan. Rincian rute terdapat pada `routes/api.php`.

#allow-table-break[
  #figure(
    caption: [Matriks Izin Akses Komponen Tindakan Rawat Jalan],
    table(
      columns: (1.3fr, 1.7fr, 1fr),
      align: (left, left, left),
      table.header([*Operasi*], [*Izin*], [*Penerima*]),
      [Baca master dan picker], [`read-tindakan-ralan-*`], [dokter, petugas],
      [Formulir dokter], [`create-tindakan-ralan-dokter`], [dokter],
      [Formulir petugas], [`create-tindakan-ralan-petugas`], [petugas],
      [Formulir dokter dan petugas], [`create-tindakan-ralan-dokter-petugas`], [dokter, petugas],
      [Riwayat per jenis], [`read-tindakan-ralan-{jenis}`], [pemegang izin],
      [Ubah dan hapus], [`update-tindakan-ralan-{jenis}`], [pemegang izin],
    ),
  )
]

== Komponen Aplikasi Desktop Emergency Code

Komponen Aplikasi Desktop Emergency Code adalah klien desktop mandiri berbasis C\# dan
WinForms pada .NET 8. Aplikasi ini berperan sebagai pengirim sekaligus penerima kode
darurat RED dan BLUE, dan sengaja tidak memakai Firebase Cloud Messaging seperti pada
aplikasi _mobile_. Penerimaan peringatan digantikan oleh _polling_ REST API berkala ke
`GET /api/v1/code-red`, sehingga aplikasi tetap dapat menerima kode darurat pada
jaringan lokal rumah sakit tanpa konfigurasi _push notification_. Komponen ini terdiri
atas sembilan sub-komponen, yaitu konfigurasi koneksi API, penentuan jenis kode dan
penanda simulasi, pengiriman kode darurat, polling penerimaan notifikasi, penentuan
penerima dan aksi status, alarm dan popup darurat, perekaman dan pemutaran voice note,
pencatatan log dan ketahanan galat, serta kendali akses.

=== Sub-komponen Konfigurasi Koneksi API dan Autentikasi

Alamat layanan API diisi pada kotak API Base URL, dirapikan dari garis miring di akhir,
lalu disimpan sebagai `BaseUrl`. Batas waktu permintaan ditetapkan 15 detik agar satu
permintaan yang menggantung tidak menahan siklus _polling_ berikutnya. Setelah login
berhasil, token Sanctum dipasang sebagai header `Authorization: Bearer` untuk seluruh
permintaan, dan `UserId` hasil login disimpan sebagai pembanding pemilik kode darurat.
Logika tersebut berada pada metode `ApiClient.Configure` dan `ApiClient.LoginAsync`.

#gambar("../assets/brand/BAB-5/desktop-emergency-code-login.png",
  caption: [Antarmuka Aplikasi Desktop Emergency Code], width: 100%)

=== Sub-komponen Penentuan Jenis Kode dan Penanda Simulasi

Jenis kode dipilih dari daftar tetap RED dan BLUE pada combobox, dengan RED sebagai
pilihan awal. Penanda simulasi berupa kotak centang yang dibaca bersama jenis kode,
lokasi, koordinat GPS, dan berkas rekaman suara ketika tombol kirim ditekan. Lokasi
wajib diisi, sedangkan koordinat dan rekaman bersifat opsional.

#kode-sumber(caption: [Pembacaan Jenis Kode dan Penanda Simulasi], ```csharp
var code = _cboCode.SelectedItem?.ToString()
    ?? "RED";
var isSimulation = _chkSimulation.Checked;
var audioPath = _voiceRecorder.CurrentFilePath;

var (ok, msg) = await _api.SendAlertAsync(
    code,
    _txtLocation.Text.Trim(),
    _txtGps.Text.Trim(),
    audioPath,
    isSimulation);
```)

Penundaan dua detik sebelum rekaman dihapus memberi waktu bagi permintaan multipart
selesai membaca berkas. Jenis kode tetap dikirim eksplisit walaupun endpoint sudah
membedakan RED dan BLUE, karena backend memvalidasi kolom `code_type`. Nilai simulasi
tidak disimpulkan di klien, melainkan dibaca kembali dari respons server sebagai
`is_simulation`; nilai null atau field yang tidak ada diperlakukan sebagai bukan
simulasi agar tetap kompatibel dengan respons versi lama. Penanda tersebut kemudian
ditampilkan pada banner bersama warna merah untuk RED dan biru untuk BLUE.

=== Sub-komponen Pengiriman Kode Darurat

Endpoint ditentukan dari jenis kode: RED memakai `/api/v1/code-red`, sedangkan BLUE
memakai `/api/v1/emergency/activate`. Apabila tersedia rekaman suara, permintaan dikirim
sebagai multipart dengan field `location`, `code_type`, `gps_coordinates`,
`is_simulation`, dan `audio`; apabila tidak ada rekaman, permintaan dikirim sebagai JSON.

#kode-sumber(caption: [Penentuan Endpoint dan Field Simulasi], ```csharp
var endpoint = codeType.Equals(
    "RED", StringComparison.OrdinalIgnoreCase)
        ? "/api/v1/code-red"
        : "/api/v1/emergency/activate";

using var form = new MultipartFormDataContent();
form.Add(new StringContent(location), "location");
form.Add(new StringContent(codeType), "code_type");

var simulationValue =
    isSimulation == true ? "1" : "0";
form.Add(
    new StringContent(simulationValue),
    "is_simulation");
```)

Nilai `is_simulation` dikirim sebagai teks `1` atau `0` pada multipart dan sebagai
boolean pada JSON. Berkas rekaman dibaca ke dalam `ByteArrayContent` dengan nama berkas
asli agar server dapat menentukan ekstensi dan menyimpannya pada direktori audio
darurat. Seluruh permintaan melewati satu pembantu yang mencatat metode, tautan, kode
status, dan durasi.

=== Sub-komponen Polling Penerimaan Notifikasi

Interval _polling_ diatur melalui kontrol angka dengan batas 1 sampai 60 detik dan nilai
awal 3 detik. Perubahan nilai langsung diteruskan ke layanan polling, dan tombol yang
sama dipakai untuk memulai atau menghentikan siklus.

#kode-sumber(caption: [Pengaturan Interval dan Kendali Siklus Polling], ```csharp
private readonly NumericUpDown _numInterval =
    new() { Minimum = 1, Maximum = 60, Value = 3 };

private void TogglePolling()
{
    _poller.IntervalSeconds =
        (int)_numInterval.Value;

    var running =
        _btnPollToggle.Text.StartsWith("Stop");
    if (running) _poller.Stop();
    else _poller.Start();
}
```)

Siklus berjalan pada tugas latar belakang dan setiap kegagalan permintaan dicatat lalu
diulang pada siklus berikutnya, sehingga gangguan jaringan tidak menghentikan
penerimaan. Hasil `GetAlertsAsync` berupa pasangan `ok` dan `alerts`; alert yang belum
dikenal dilaporkan sebagai baru, sedangkan alert yang statusnya berubah dilaporkan
terpisah. Siklus pertama menandai seluruh alert yang sudah ada sebagai riwayat sehingga
masuk aplikasi tidak memunculkan popup atau alarm untuk kode darurat lama.

#kode-sumber(caption: [Pembandingan Status Alert pada Siklus Polling], ```csharp
if (ok)
{
    foreach (var a in alerts)
    {
        if (!_knownStatus.TryGetValue(
                a.Id, out var prev))
        {
            _knownStatus[a.Id] = a.Status;
            AlertReceived?.Invoke(a);
        }
        else if (prev != a.Status)
        {
            _knownStatus[a.Id] = a.Status;
            AlertStatusChanged?.Invoke(a);
        }
    }
}
```)

=== Sub-komponen Penentuan Penerima Notifikasi dan Aksi Status

Sebuah alert hanya menjadi notifikasi apabila statusnya AKTIF, bukan kiriman pengguna
sendiri, dan jendela aplikasi tidak sedang aktif. Pemeriksaan fokus jendela mencegah
alarm berbunyi ketika petugas sedang melihat aplikasi, sedangkan popup hanya muncul
ketika jendela utama diperkecil.

#kode-sumber(caption: [Penentuan Penerima Notifikasi], ```csharp
// pengirim tidak menerima notifikasi sendiri
if (a.OwnerUserId == _api.UserId)
{
    return;
}

if (!a.Status.Equals("AKTIF",
        StringComparison.OrdinalIgnoreCase))
{
    return;
}

bool hasFocus =
    WindowState != FormWindowState.Minimized
    && ContainsFocus;
```)

Aksi terhadap kode darurat dikirim sebagai perubahan status ke endpoint yang sama dengan
aplikasi _mobile_, yaitu `DITANGANI`, `NONAKTIF`, dan `DIBATALKAN`. Pesan kesalahan dari
server, termasuk penolakan karena izin tidak mencukupi, ditampilkan pada bilah status
dan dicatat pada log tanpa menghentikan aplikasi.

=== Sub-komponen Alarm dan Popup Darurat

Alarm berbunyi berdasarkan satu keputusan tunggal, yaitu berbunyi apabila tidak
di-_mute_, ada kode darurat aktif, dan tidak sedang ada pemutaran voice note. Semua
perubahan keadaan bermuara pada satu metode penyegaran, sehingga keputusan _mute_, status,
dan pemutaran audio tidak saling bertentangan.

#kode-sumber(caption: [Keputusan Tunggal Alarm], ```csharp
bool shouldRing;

lock (_sync)
{
    shouldRing = !_isMuted
        && _activeAlertPresent
        && !_audioPlaybackPaused;
}

if (shouldRing)
    StartAlarmIfNeeded();
else
    StopAlarm();
```)

Suara alarm berupa berkas WAV yang diputar berulang oleh pekerja latar belakang. Setiap
siklus menunggu 50 milidetik dan memeriksa keadaan _mute_, keberadaan alert aktif, serta
penangguhan audio, sehingga pengulangan berhenti kurang dari satu siklus tunggu setelah
keadaan berubah. Durasi klip dibaca dari header WAV melalui pemindaian potongan `fmt`
dan `data`, sehingga lama tunggu sesuai panjang klip sebenarnya. Popup darurat merupakan
formulir tambahan yang selalu berada di atas jendela lain, memuat banner berwarna sesuai
jenis kode, tombol _mute_, dan pemutar voice note.

=== Sub-komponen Perekaman dan Pemutaran Voice Note

Perekaman memakai `WaveInEvent` dari pustaka NAudio dengan format 44100 Hz, 16 bit, satu
kanal, dan disimpan sebagai berkas WAV sementara yang dilampirkan pada permintaan
pengiriman. Nama berkas dibentuk dari GUID agar dua rekaman tidak saling menimpa.

#kode-sumber(caption: [Perekaman Suara ke Berkas Sementara], ```csharp
var directory = Path.Combine(
    Path.GetTempPath(),
    "HastaKhanzaEmergencyAudio");
Directory.CreateDirectory(directory);

CurrentFilePath = Path.Combine(
    directory,
    $"emergency_{Guid.NewGuid():N}.wav");

_waveIn = new WaveInEvent
{
    WaveFormat = new WaveFormat(44100, 16, 1),
    BufferMilliseconds = 50
};
```)

Pemutaran menerima dua bentuk sumber, yaitu berkas lokal hasil perekaman dan alamat audio
dari server. Alamat HTTP diunduh lebih dahulu ke berkas sementara, lalu diputar melalui
`AudioFileReader` dan `WaveOutEvent`; berkas unduhan dihapus setelah pemutaran selesai.
Selama voice note diputar, alarm ditangguhkan melalui `SetAudioPlaybackPaused(true)` dan
diaktifkan kembali setelah pemutaran selesai.

=== Sub-komponen Pencatatan Log dan Ketahanan Galat

Seluruh permintaan HTTP melewati satu pembantu pengiriman yang mencatat metode, tautan,
kode status, dan durasi ke panel log sekaligus ke berkas `logs/desktop-YYYY-MM-DD.log`.
Pencatatan juga menandai permintaan yang gagal karena koneksi, sehingga perilaku
_polling_ dapat ditelusuri. Penulisan dilakukan dengan pengunci tunggal dan kegagalan
penulisan diabaikan agar pencatatan tidak pernah menghentikan aplikasi.

#kode-sumber(caption: [Penulisan Log Berkas dan Panel Antarmuka], ```csharp
public static void Log(string message)
{
    var line =
        $"{DateTime.Now:HH:mm:ss.fff} {message}";

    lock (Gate)
    {
        try
        {
            File.AppendAllText(
                _file, line + Environment.NewLine);
        }
        catch
        {
        }
    }
}
```)

Ketahanan galat juga diterapkan pada tingkat aplikasi: pengecualian yang tidak tertangani
pada antarmuka maupun domain aplikasi dicatat lengkap dengan jejak tumpukan sebelum
aplikasi berhenti, sehingga penyebab kegagalan tetap dapat ditelusuri dari berkas log.

=== Sub-komponen Kendali Akses (RBAC)

Aplikasi _desktop_ tidak menghitung sendiri kewenangan pengguna. Keputusan akhir tetap
berada pada kebijakan server, sedangkan aplikasi hanya menampilkan pesan penolakan yang
diterima. Untuk kebutuhan tampilan, aplikasi meminta ringkasan izin per pengguna pada
endpoint `GET /code-red/{id}/permissions` dan mencatat tiga penanda yang mencerminkan
kebijakan `PanicAlertPolicy`, yaitu `can_cancel`, `can_handle`, dan `can_deactivate`.
Apabila pengguna tidak berwenang, server membalas `403`; aplikasi menampilkan pesan
pada bilah status dan mencatatnya pada log, tanpa menghentikan siklus _polling_.

== Komponen Autentikasi dan Halaman Pengguna

Komponen Autentikasi dan Halaman Pengguna menjadi pintu masuk aplikasi _mobile_. Komponen
ini mencakup halaman login, halaman beranda, dan halaman profil, beserta dukungan pada
layanan API berupa _endpoint_ profil dan registrasi token perangkat. Komponen ini terdiri
atas tiga sub-komponen, yaitu login dan penyimpanan token, registrasi token perangkat,
serta beranda dan profil pengguna.

=== Sub-komponen Login dan Penyimpanan Token

Halaman login pada `login_screen.dart` memvalidasi format email dan kata sandi di sisi
klien, lalu memanggil `AuthService.login`. Metode tersebut mengirim `POST /auth/login`
melalui `ApiClient` dan menyimpan token Sanctum hasil login, sehingga seluruh permintaan
berikutnya membawa header `Authorization: Bearer`.

#kode-sumber(caption: [Login dan Penyimpanan Token Autentikasi], ```dart
final response = await _apiClient.post(
  '/auth/login',
  body: {'email': email, 'password': password},
);

if (response.statusCode >= 200 &&
    response.statusCode < 300) {
  final data = jsonDecode(response.body);

  final token = data['token'];
  if (token is String && token.isNotEmpty) {
    await ApiService.saveToken(token);
  }
}
```)

Setelah token tersimpan, halaman login meneruskannya ke layanan notifikasi agar perangkat
dapat didaftarkan sebagai penerima _push notification_, kemudian berpindah ke beranda
dengan `pushReplacement` sehingga tombol kembali tidak membawa pengguna ke halaman login.
Kegagalan login ditampilkan sebagai _snackbar_ berwarna merah, dan indikator pemuatan
selalu dimatikan kembali pada blok `finally` agar tombol login dapat dipakai lagi.

#gambar("../assets/brand/BAB-5/login.png",
  caption: [Halaman Login Aplikasi _Mobile_], width: 45%)

=== Sub-komponen Registrasi Token Perangkat

Penerima notifikasi ditentukan dari tabel `device_tokens`. Pada versi awal, baris token
dicari berdasarkan nilai token itu sendiri. Karena token Firebase Cloud Messaging dapat
diperbarui oleh perangkat @fcm-docs, setiap pembaruan menghasilkan baris baru sementara
token lama tetap tercatat aktif. Perbaikan pada `DeviceTokenController::registerToken`
mengganti kunci pencarian menjadi `device_id`, sehingga satu perangkat selalu menempati
satu baris dan tokennya cukup diperbarui.

#kode-sumber(caption: [Registrasi Token Berdasarkan Identitas Perangkat], ```php
$deviceToken = DeviceToken::where('user_id', $userId)
    ->where('device_id', $request->device_id)
    ->first();

if ($deviceToken) {
    $deviceToken->update([
        'device_token' => $request->device_token,
        'is_active' => true,
    ]);
} else {
    DeviceToken::create([
        'user_id' => $userId,
        'device_id' => $request->device_id,
        'device_token' => $request->device_token,
    ]);
}
```)

Daftar token aktif yang bersih ini menjadi dasar penentuan penerima pada Komponen Kode
Darurat dan Komponen Notifikasi Kustom yang dibahas berikutnya.

=== Sub-komponen Beranda dan Profil Pengguna

Halaman beranda pada `home_screen.dart` disusun dari widget terpisah, yaitu
`DashboardHeader` untuk sapaan pengguna, `FeaturesGrid` untuk kartu menu, serta widget
ringkasan pasien dan tugas. Pemisahan ini membuat setiap bagian dapat diubah tanpa
menyentuh bagian lain, dan menjadi tempat komponen lain menempelkan kartu menunya. Halaman
profil pada `profile_screen.dart` memuat data pengguna dari `GET /auth/me`. _Endpoint_
tersebut diperbarui agar memuat relasi `roles`, sehingga peran pengguna dapat ditampilkan
tanpa permintaan tambahan. Tombol keluar menghapus token yang tersimpan sebelum kembali ke
halaman login.

#gambar("../assets/brand/BAB-5/dashboard.png",
  caption: [Halaman Beranda Aplikasi _Mobile_ dan Kartu Menu Fitur], width: 45%)

#gambar("../assets/brand/BAB-5/profil.png",
  caption: [Halaman Profil Aplikasi _Mobile_], width: 90%)

== Komponen Kode Darurat pada Aplikasi Mobile

Komponen ini merupakan sisi aplikasi _mobile_ dan layanan API dari fitur kode darurat
Code Red dan Code Blue, yang _endpoint_-nya juga dipakai oleh aplikasi _desktop_ pada
komponen sebelumnya. Pembahasan difokuskan pada pengisian formulir, perekaman suara,
penyimpanan alert, dan pemantauan pada web manajemen. Aturan perubahan status alert,
yaitu penanganan, pembatalan, dan penonaktifan, berada di luar cakupan komponen ini.
Komponen ini terdiri atas empat sub-komponen, yaitu formulir aktivasi dan penanda
simulasi, perekaman voice note lintas platform, penyimpanan alert dan log pengiriman,
serta pemantauan kode darurat pada web manajemen.

=== Sub-komponen Formulir Aktivasi dan Penanda Simulasi

Formulir pada `emergency_form_screen.dart` dibuka dari kartu kode darurat di beranda
dengan membawa jenis kode dan warnanya. Unit kejadian wajib diisi, baik dipilih dari
daftar maupun diketik manual. Koordinat GPS diambil otomatis menggunakan Geolocator
dengan memeriksa layanan lokasi dan izin secara bertahap.

#gambar("../assets/brand/BAB-5/code-red.png",
  caption: [Formulir Aktivasi Code RED dan Perekaman Voice Note], width: 95%)

#kode-sumber(caption: [Pengambilan Koordinat GPS Secara Bertahap], ```dart
if (!await Geolocator.isLocationServiceEnabled()) {
  setState(() =>
      _location = 'Layanan lokasi nonaktif');
  return;
}

var permission = await Geolocator.checkPermission();
if (permission == LocationPermission.denied) {
  permission = await Geolocator.requestPermission();
}

if (permission == LocationPermission.deniedForever) {
  setState(() =>
      _location = 'Izin lokasi ditolak permanen');
  return;
}

final position = await Geolocator.getCurrentPosition(
    desiredAccuracy: LocationAccuracy.high);
_location = 'Lat: ${position.latitude}, '
    'Lng: ${position.longitude}';
```)

Kegagalan pengambilan lokasi tidak menghalangi pengiriman. Kolom koordinat diisi
keterangan penyebabnya, sedangkan unit kejadian tetap menjadi lokasi utama. Formulir
juga memuat sakelar simulasi yang dikirim sebagai `is_simulation` dan disimpan pada
kolom baru tabel `panic_alerts`, sehingga latihan kode darurat dapat dibedakan dari
kejadian sebenarnya pada banner maupun pada web manajemen. Pengiriman ditolak selama
rekaman suara masih berjalan.

#gambar("../assets/brand/BAB-5/code-blue.png",
  caption: [Formulir Aktivasi Code BLUE dan Perekaman Voice Note], width: 95%)

=== Sub-komponen Perekaman Voice Note Lintas Platform

Aplikasi dijalankan pada Android dan pada peramban sebagai Flutter Web, sehingga perekaman
suara memakai format yang berbeda per platform. Pada Android, rekaman disimpan sebagai
berkas WAV 44,1 kHz satu kanal. Pada peramban, rekaman memakai AAC dalam wadah M4A apabila
_encoder_ tersebut didukung, karena WebKit pada iOS tidak dapat memutar WebM, dan beralih ke
Opus dalam wadah WebM apabila tidak. Hasil rekaman pun berbeda bentuk, yaitu jalur berkas
lokal pada Android dan alamat _blob_ pada peramban. Perbedaan ini diselesaikan dengan
_conditional import_.

#kode-sumber(caption: [Pemilihan Pembaca Audio Berdasarkan Platform], ```dart
// audio_file_reader.dart
export 'audio_file_reader_stub.dart'
    if (dart.library.html) 'audio_file_reader_web.dart'
    if (dart.library.io) 'audio_file_reader_io.dart';
```)

Ketiga berkas menyediakan fungsi `readAudioFile` dengan tanda tangan yang sama. Versi
`_io` membaca berkas melalui `File.readAsBytes`, sedangkan versi `_web` mengambil _blob_
melalui `window.fetch` lalu mengubahnya menjadi `Uint8List`. Dengan cara ini
`EmergencyService` cukup memanggil `readAudioFile` tanpa percabangan platform, dan
kompilator hanya menyertakan berkas yang sesuai dengan platform tujuan.

=== Sub-komponen Penyimpanan Alert dan Log Pengiriman

`EmergencyService.submitPanicAlert` mengirim permintaan _multipart_ ke `/code-red` untuk
RED atau `/emergency/activate` untuk BLUE, berisi unit, jenis kode, koordinat, penanda
simulasi, dan rekaman suara. Pada layanan API, `PanicAlertController::store` memvalidasi
masukan, menyimpan rekaman pada direktori `emergency-audios`, lalu membuat baris alert
berstatus AKTIF.

#kode-sumber(caption: [Validasi dan Penyimpanan Rekaman Alert], ```php
$validated = $request->validate([
    'location' => 'required|string',
    'gps_coordinates' => 'nullable|string',
    'code_type' => 'required|string|in:BLUE,RED',
    'audio' => 'nullable|file|max:10240',
    'is_simulation' => 'nullable|boolean',
]);

if ($request->hasFile('audio')) {
    $audioPath = $request->file('audio')
        ->store('emergency-audios', 'public');
}
```)

Alert disimpan lebih dahulu sebelum notifikasi dikirim, sehingga gangguan pada Firebase
tidak menghilangkan data kejadian. Hasil setiap pengiriman dicatat pada tabel
`notification_logs` dengan status SENT atau FAILED.

#kode-sumber(caption: [Pencatatan Hasil Pengiriman Notifikasi Darurat], ```php
try {
    $result = $this->firebaseService->sendToTopic(
        'emergency', $title, $body, $payload);

    NotificationLog::create([
        'panic_alert_id' => $alert->id,
        'type' => $alert->code_type,
        'message' => 'FCM topic emergency sent: '
            . $this->firebaseMessageId($result),
        'status' => 'SENT',
    ]);
} catch (Throwable $exception) {
    NotificationLog::create([
        'panic_alert_id' => $alert->id,
        'type' => $alert->code_type,
        'message' => $exception->getMessage(),
        'status' => 'FAILED',
    ]);
}
```)

Respons API memisahkan status penyimpanan dan status notifikasi, sehingga aplikasi dapat
menampilkan pesan "tersimpan, namun notifikasi gagal dikirim" alih-alih kegagalan total.
Alamat rekaman dikirim sebagai tautan `/api/v1/media/...` yang dialirkan melalui Laravel,
bukan tautan langsung ke direktori penyimpanan, agar header CORS selalu terpasang dan
rekaman dapat diputar dari Flutter Web.

=== Sub-komponen Pemantauan Kode Darurat pada Web Manajemen

Halaman kode darurat pada web manajemen mengambil daftar dan detail alert melalui
`GET /code-red` dan `GET /code-red/{id}`. Halaman detail menampilkan jenis kode, unit,
koordinat GPS, pelapor, status, penanda simulasi, serta pemutar rekaman suara langsung
pada peramban. Perubahan status dari halaman ini dikirim ke _endpoint_ yang sama dengan
aplikasi _mobile_, sehingga keputusan boleh atau tidaknya perubahan tetap berada pada
layanan API.

== Komponen Notifikasi Kustom dan Kotak Masuk

Selain kode darurat, admin memerlukan sarana untuk mengirim pemberitahuan biasa, misalnya
pengumuman atau pengingat, kepada pengguna tertentu maupun kelompok peran. Notifikasi
semacam ini juga perlu dapat dibaca ulang, karena _push notification_ hanya tampil sesaat.
Komponen ini terdiri atas empat sub-komponen, yaitu pengiriman notifikasi kustom, kotak
masuk notifikasi terpadu, banner notifikasi kustom, dan halaman notifikasi aplikasi
_mobile_.

=== Sub-komponen Pengiriman Notifikasi Kustom

Admin menyusun notifikasi pada halaman web manajemen dengan memilih target berupa satu
pengguna (`user`) atau satu peran (`group`). Masukan divalidasi oleh
`SendCustomNotificationRequest`, kemudian `CustomNotificationController::store` menyimpan
catatan berstatus `pending` sebelum mencari token tujuan.

#kode-sumber(caption: [Penentuan Token Tujuan Notifikasi Kustom], ```php
if ($targetType === 'user') {
    return DeviceToken::where('user_id', $targetValue)
        ->where('is_active', true)
        ->pluck('device_token')
        ->toArray();
}

$role = Role::where('name', $targetValue)->first();
if (! $role) {
    return [];
}

return DeviceToken::whereIn('user_id',
        $role->users()->pluck('users.id'))
    ->where('is_active', true)
    ->pluck('device_token')
    ->unique()
    ->values()
    ->toArray();
```)

Apabila tidak ada token aktif, catatan diubah menjadi `failed` dan admin menerima pesan
yang menjelaskan penyebabnya. Apabila sebagian perangkat gagal, catatan tetap berstatus
`sent` dengan jumlah perangkat yang berhasil serta pesan galat yang tersimpan. Riwayat
pengiriman beserta statusnya ditampilkan pada halaman daftar dan detail notifikasi di web
manajemen. Akses baca, kirim, dan hapus masing-masing dijaga izin
`read-custom-notification`, `send-custom-notification`, dan `delete-custom-notification`.

=== Sub-komponen Kotak Masuk Notifikasi Terpadu

Kotak masuk disimpan pada tabel `notifications` dengan satu baris per penerima. Kolom
`source_type` membedakan asal notifikasi (`code_red`, `code_blue`, atau `custom`), kolom
`data` menyimpan muatan khusus tiap jenis dalam bentuk JSON, dan kolom `status` mencatat
sudah atau belum dibaca. Baris dibuat oleh `NotificationFanoutService` berdampingan dengan
pengiriman FCM, bukan menggantikannya. Untuk kode darurat, penerimanya adalah seluruh
pengguna dengan token aktif, sama dengan pelanggan topik `emergency`.

#kode-sumber(caption: [Pembuatan Baris Kotak Masuk untuk Kode Darurat], ```php
$userIds = DeviceToken::where('is_active', true)
    ->distinct()
    ->pluck('user_id');

$rows = $userIds->map(fn ($userId) => [
    'id' => (string) Str::uuid(),
    'user_id' => $userId,
    'source_type' => $sourceType,
    'source_id' => $alert->id,
    'title' => $title,
    'body' => $body,
    'data' => json_encode($data),
    'status' => Notification::STATUS_UNREAD,
])->all();

Notification::insert($rows);
```)

Seluruh baris disisipkan dengan satu kueri. Karena `insert` tidak melewati model Eloquent,
UUID dan kolom waktu diisi secara eksplisit; kolom waktu dipangkas dari kutipan. Ketika
status sebuah alert berubah, `syncPanicAlertStatus` memperbarui nilai `data.status` pada
seluruh baris terkait, sehingga kotak masuk tidak menampilkan status yang sudah usang.
Aplikasi mengakses kotak masuk melalui _endpoint_ `notifications-inbox` untuk daftar,
jumlah belum dibaca, tandai dibaca, dan tandai semua dibaca. Setiap kueri selalu dibatasi
pada `user_id` pemilik token.

=== Sub-komponen Banner Notifikasi Kustom

Notifikasi kustom yang tiba ketika aplikasi sedang dibuka diteruskan dari layanan FCM ke
`CustomNotificationHandler`, yaitu objek tunggal yang menyiarkan setiap kejadian melalui
_broadcast stream_. Beranda mendengarkan _stream_ tersebut dan menampilkan
`CustomNotificationBanner`.

#kode-sumber(caption: [Penyiaran Notifikasi Kustom ke Antarmuka], ```dart
final _controller = StreamController<
    CustomNotificationEvent>.broadcast();

Stream<CustomNotificationEvent> get stream =>
    _controller.stream;

void onReceived({
  required String title,
  required String body,
  String? notificationId,
  String? sentAt,
}) {
  if (_controller.isClosed) return;
  _controller.add(CustomNotificationEvent(
    title: title,
    body: body,
    notificationId: notificationId,
    sentAt: sentAt,
  ));
}
```)

Penggunaan _stream_ memisahkan layanan FCM dari antarmuka, sehingga layanan tidak perlu
mengetahui layar yang sedang aktif. Banner sengaja dirancang berbeda dari banner kode
darurat: berbentuk _toast_ kompak berwarna biru, tidak berkedip, dan tidak memenuhi layar,
agar urgensinya tidak tertukar dengan Code Red atau Code Blue. Banner tidak hilang
otomatis, melainkan tetap tampil sampai pengguna mengetuknya untuk membuka halaman
notifikasi atau menutupnya secara manual, sehingga pemberitahuan tidak terlewat.

=== Sub-komponen Halaman Notifikasi Aplikasi Mobile

Halaman notifikasi pada `notification_screen.dart` menampilkan isi kotak masuk dalam
bentuk kartu yang dapat dibuka, dilengkapi penyaring "Belum dibaca", tombol tandai semua
dibaca, dan tarik untuk memuat ulang. Kartu kode darurat menampilkan kode, unit, status,
dan pemutar voice note. Status dibaca diperbarui saat kartu pertama kali dibuka.

#kode-sumber(caption: [Penandaan Notifikasi Dibaca Saat Kartu Dibuka], ```dart
Future<void> _toggleExpand() async {
  setState(() => _expanded = !_expanded);

  // tandai dibaca sekali, saat pertama dibuka
  if (_expanded && widget.item.isUnread &&
      !_markReadInFlight) {
    _markReadInFlight = true;
    widget.onMarkedAsRead(); // pembaruan lokal
    await ApiService
        .markNotificationRead(widget.item.id);
  }
}
```)

Pembaruan lokal dilakukan lebih dahulu agar penanda dan jumlah belum dibaca langsung
berubah tanpa menunggu server, sedangkan penanda `_markReadInFlight` mencegah permintaan
ganda ketika kartu dibuka-tutup berulang. Pada tombol tandai semua dibaca, kegagalan
permintaan memicu pemuatan ulang agar tampilan kembali sinkron dengan server. Galat
pemutaran rekaman, misalnya karena CORS atau format yang tidak didukung, diterjemahkan
menjadi pesan yang dapat dipahami pengguna.

#gambar("../assets/brand/BAB-5/notifikasi.png",
  caption: [Halaman Notifikasi Aplikasi _Mobile_], width: 42%)

== Komponen Blog

Komponen Blog menyediakan artikel informasi kesehatan yang dikelola admin melalui web
manajemen dan dibaca melalui aplikasi _mobile_. Komponen ini terdiri atas tiga
sub-komponen, yaitu layanan API blog, pengelolaan blog pada web manajemen, dan tampilan
blog pada aplikasi _mobile_.

=== Sub-komponen Layanan API Blog

`BlogController` menyediakan _endpoint_ baca yang bersifat publik serta _endpoint_ tulis
yang dijaga izin `create-blog`, `update-blog`, dan `delete-blog`. Kunci utama blog berupa
UUID, dan _slug_ dibentuk unik dari judul melalui `Blog::generateSlug`. Status artikel
hanya `draft` atau `published`, dengan tanggal terbit yang diatur sebagai berikut.

#kode-sumber(caption: [Penentuan Tanggal Terbit Blog], ```php
$publishedAt = $blog->published_at;

if ($validated['status'] === 'published'
    && $blog->status !== 'published') {
    $publishedAt = Carbon::now();
} elseif ($validated['status'] === 'draft') {
    $publishedAt = null;
}
```)

Tanggal terbit hanya diisi ketika artikel berpindah ke status `published`, sehingga
menyunting artikel yang sudah terbit tidak mengubah tanggal terbitnya. _Endpoint_
`toggle-publish` disediakan untuk mengubah status tanpa mengirim ulang isi artikel.
Gambar dan media di dalam artikel diunggah melalui `upload-media`, yang mengembalikan
alamat berkas dalam kunci `location` sesuai format yang diharapkan editor teks.

=== Sub-komponen Pengelolaan Blog pada Web Manajemen

Halaman blog pada web manajemen menyediakan daftar dengan penyaring status, formulir
tambah dan ubah, serta halaman pratinjau. Isi artikel disusun dengan editor TinyMCE yang
unggahan medianya diarahkan ke `upload-media`. _Thumbnail_ diperlakukan dengan pola yang
sama: berkas diunggah lebih dahulu ke layanan API, lalu alamat yang dikembalikan dikirim
sebagai kolom `thumbnail` saat menyimpan artikel. Dengan pola ini web manajemen tidak
pernah menyimpan berkas di servernya sendiri, dan aplikasi _mobile_ membaca berkas dari
sumber yang sama.

=== Sub-komponen Tampilan Blog pada Aplikasi Mobile

Daftar artikel dimuat oleh `BlogService.getBlogs` dan hanya menampilkan artikel
berstatus `published`. Halaman detail merender isi HTML menggunakan `flutter_html`.
Alamat gambar di dalam isi artikel umumnya mengarah ke direktori `/storage` yang tidak
menyertakan header CORS, sehingga gambar gagal dimuat pada Flutter Web. Oleh karena itu,
seluruh atribut `src` dan `href` ditulis ulang sebelum dirender.

#kode-sumber(caption: [Penulisan Ulang Alamat Media pada Isi Blog], ```dart
return html.replaceAllMapped(
  RegExp(r'''(src|href)="([^"]+)"'''),
  (m) {
    final attr = m.group(1)!;
    var url = m.group(2)!;

    if (url.startsWith('data:') ||
        url.startsWith('#') ||
        url.startsWith('mailto:')) {
      return m.group(0)!;
    }

    if (!url.startsWith('http')) {
      final path =
          url.startsWith('/') ? url : '/$url';
      url = '$origin$path';
    }

    return '$attr="${ApiConfig.mediaUrl(url)}"';
  },
);
```)

Alamat relatif dilengkapi dengan alamat asal server, kemudian diteruskan ke
`ApiConfig.mediaUrl` yang mengubah awalan `/storage/` menjadi `/api/v1/media/`. Alamat
khusus seperti `data:`, jangkar halaman, dan `mailto:` dibiarkan apa adanya.

== Komponen Laporan dan Permintaan

Komponen Laporan dan Permintaan menjadi saluran bagi petugas untuk menyampaikan
pengaduan _bug_, permintaan fitur, atau laporan lain kepada unit tujuan. Formulir
pengiriman pada aplikasi _mobile_ dikembangkan oleh anggota tim lain, sehingga pembahasan
pada bagian ini mencakup layanan API dan halaman pengelolaan pada web manajemen. Komponen
ini terdiri atas dua sub-komponen, yaitu layanan API laporan dan permintaan serta
pengelolaan laporan pada web manajemen.

#gambar("../assets/brand/BAB-5/aduan-request-membuataduan.png",
  caption: [Antarmuka Aduan dan Request Fitur pada Aplikasi _Mobile_], width: 100%)

=== Sub-komponen Layanan API Laporan dan Permintaan

Laporan disimpan pada tabel `report_requests` dengan kunci UUID, jenis `pengaduan_bug`,
`request_fitur`, atau `lainnya`, unit pelapor, unit tujuan, dan status `open`,
`in_progress`, `resolved`, atau `closed`. Satu _endpoint_ penyimpanan melayani dua klien
dengan cara mengirim tangkapan layar yang berbeda.

#kode-sumber(caption: [Dua Mode Tangkapan Layar dan Penyesuaian Tanggal Laporan], ```php
if ($request->hasFile('screenshot')) {
    // aplikasi mobile: berkas dikirim langsung
    $path = $request->file('screenshot')
        ->store('report_requests', 'public');
} elseif (! empty($validated['screenshot_url'])) {
    // web manajemen: alamat hasil unggahan
    $path = 'external:' . $validated['screenshot_url'];
}

$item = ReportRequest::create($data);

if (! empty($validated['created_at'])) {
    $item->created_at = $validated['created_at'];
    $item->saveQuietly();
}
```)

Awalan `external:` membedakan alamat yang sudah jadi dari jalur berkas lokal. Aksesor
`screenshot_url` pada model mengubah keduanya menjadi alamat yang dapat dibuka, dan saat
laporan dihapus hanya berkas lokal yang ikut dihapus dari penyimpanan. Tanggal laporan
dapat disesuaikan setelah baris dibuat, karena Eloquent selalu mengisi `created_at`
dengan waktu saat penyimpanan; `saveQuietly` dipakai agar penyesuaian ini tidak memicu
_event_ model. Daftar laporan dapat disaring berdasarkan jenis, status, dan laporan milik
sendiri. Perubahan status dijaga izin `update-report-request`, sedangkan penghapusan
dijaga izin `delete-report-request`.

=== Sub-komponen Pengelolaan Laporan pada Web Manajemen

Halaman laporan pada web manajemen menyediakan daftar dengan penyaring, halaman detail
untuk mengubah status, serta formulir bagi admin untuk mencatat laporan atas nama pengguna
tertentu. Formulir tersebut memuat pilihan pengguna dari `GET /users`, daftar unit,
status awal, dan tanggal laporan. Tangkapan layar diunggah lebih dahulu ke
`/report-requests/upload-screenshot`, kemudian alamat hasilnya dikirim sebagai
`screenshot_url`, sesuai mode kedua pada layanan API.

== Komponen Manajemen Hak Akses dan Pemetaan Akun Khanza

Model RBAC pada Bab IV memerlukan data izin yang lengkap, alat bagi admin untuk
mengaturnya, serta penghubung antara akun Hasta Khanza dengan identitas dokter dan
petugas pada SIMRS Khanza. Penghubung tersebut dipakai oleh `KhanzaActor` pada Komponen
Pemeriksaan Pasien untuk menentukan cakupan data. Komponen ini terdiri atas empat
sub-komponen, yaitu izin efektif dan katalog izin, halaman manajemen pengguna dan peran,
koneksi basis data Khanza dan pemetaan akun, serta sinkronisasi peran otomatis.

=== Sub-komponen Izin Efektif dan Katalog Izin

Seorang pengguna dapat memperoleh izin secara langsung maupun melalui peran yang
dimilikinya. Metode `effectivePermissions` pada model `User` menggabungkan kedua sumber
tersebut, sehingga daftar izin yang ditampilkan kepada admin sama dengan izin yang
sebenarnya berlaku.

#kode-sumber(caption: [Penggabungan Izin Langsung dan Izin dari Peran], ```php
public function effectivePermissions()
{
    $this->loadMissing('roles.permissions',
        'permissions');

    $permissionIds = $this->permissions->pluck('id');

    foreach ($this->roles as $role) {
        $permissionIds = $permissionIds->merge(
            $role->permissions->pluck('id'));
    }

    return Permission::whereIn('id',
        $permissionIds->unique()->values())->get();
}
```)

Metode ini dipakai pada _endpoint_ daftar dan detail pengguna, dan perilakunya diuji
melalui `RbacUserManagementTest`. Pengujian tersebut mencakup pembuatan peran beserta
izinnya, penolakan data pengguna yang tidak valid dengan kode `422`, serta kemunculan izin
turunan peran pada daftar pengguna. Katalog izin disusun pada `RbacSeeder`, dikelompokkan
per kategori seperti `user`, `rbac`, `code-red`, `blog`, `custom-notification`,
`report-request`, `doctor-patient`, dan `igd`. Penyisipan memakai `firstOrCreate`
berdasarkan nama izin, sehingga _seeder_ dapat dijalankan berulang kali tanpa menimbulkan
duplikasi.

=== Sub-komponen Halaman Manajemen Pengguna dan Peran

Halaman manajemen pengguna dan peran pada web manajemen menyediakan operasi tambah, ubah,
dan hapus untuk keduanya. Pada formulir peran, izin ditampilkan sebagai kotak centang yang
dikelompokkan per kategori sesuai katalog izin, sehingga admin dapat memberikan seluruh
izin satu modul sekaligus. Halaman ini awalnya dibangun langsung di atas model Eloquent.
Selanjutnya, pengembang utama proyek memindahkan seluruh panel agar membaca dan menulis
melalui layanan API, sehingga _controller_ saat ini memanggil _endpoint_ `/users`, `/roles`,
dan `/permissions`, sedangkan pengelompokan izin per kategori tetap dipertahankan.

=== Sub-komponen Koneksi Basis Data Khanza dan Pemetaan Akun

Layanan API memiliki koneksi basis data kedua bernama `khanza` yang mengarah ke basis data
SIMRS Khanza. Pada tahap awal, hubungan pengguna dengan dokter disimpan pada tabel
`dokters`. Karena petugas dan perawat juga perlu dipetakan, tabel tersebut digantikan
tabel `akun_khanza` yang menyimpan satu pengenal Khanza per pengguna. Pengenal disimpan
terenkripsi AES, sama seperti cara SIMRS Khanza menyimpan pengenal pada tabel `user`
miliknya, dan diubah ke base64 agar aman disimpan pada kolom teks.

#kode-sumber(caption: [Pembacaan Pengenal Khanza Terenkripsi], ```php
$akun = AkunKhanza::where('user_id', $user->id)
    ->first();

if (! $akun) {
    return null;
}

$row = DB::selectOne(
    'SELECT CAST(AES_DECRYPT(FROM_BASE64(?), ?)'
    . ' AS CHAR) AS identifier',
    [$akun->id_user_khanza,
        config('khanza.aes_key')]
);
```)

Dekripsi memakai fungsi bawaan MySQL agar hasilnya identik dengan mekanisme Khanza tanpa
mengimplementasikan ulang AES di PHP. Kunci enkripsi dibaca dari konfigurasi lingkungan,
bukan ditulis di kode. Pengenal hasil dekripsi kemudian dicocokkan secara terpisah ke
`dokter.kd_dokter` dan `petugas.nip` pada `KhanzaAccountResolver`, karena satu pengguna
dapat terdaftar sebagai keduanya. Seorang petugas dianggap perawat apabila kode jabatannya
termasuk daftar pada `KHANZA_PERAWAT_JABATAN` dan statusnya masih aktif, sehingga daftar
jabatan dapat diubah tanpa merilis ulang kode.

=== Sub-komponen Sinkronisasi Peran Otomatis

Pemetaan akun dikelola melalui `AkunKhanzaController` pada layanan API dan halaman
pemetaan akun pada web manajemen. Admin mencari dokter atau petugas berdasarkan nama,
memilih pengenal yang sesuai, lalu menghubungkannya ke pengguna. Setiap kali pemetaan
dibuat atau pengenalnya diubah, peran pengguna disamakan dengan hasil pencocokan tersebut.

#kode-sumber(caption: [Penyamaan Peran Berdasarkan Hasil Pemetaan], ```php
foreach ($map as $resolveKey => $roleName) {
    $shouldHave = $resolved[$resolveKey] ?? false;
    $currentlyHas = $user->hasRole($roleName);

    if ($shouldHave && ! $currentlyHas) {
        $user->assignRole($roleName);
    } elseif (! $shouldHave && $currentlyHas) {
        $user->removeRole($roleName);
    }
}
```)

Hanya peran yang terdaftar pada `khanza.role_sync_map`, yaitu dokter, petugas, dan
perawat, yang disentuh. Peran lain seperti admin tidak pernah diberikan maupun dicabut
oleh proses ini. Pada halaman daftar pemetaan, status dokter, petugas, atau perawat
ditampilkan sebagai hasil pencocokan yang dihitung saat itu, bukan kolom yang disimpan,
sehingga tampilan selalu mengikuti data terbaru pada SIMRS Khanza.

== Komponen Tindakan Rawat Inap

Komponen Tindakan Rawat Inap dikembangkan lebih dahulu dibandingkan Komponen Tindakan
Rawat Jalan, dengan _endpoint_ tindakan rawat inap pada layanan API yang dikembangkan
anggota tim lain. Ketika tindakan rawat jalan dibangun, antarmuka kedua kategori disatukan
menjadi widget bersama seperti yang diuraikan pada Komponen Tindakan Rawat Jalan. Bagian
ini menguraikan rancangan awal tindakan rawat inap yang menjadi dasar penyatuan tersebut.
Komponen ini terdiri atas tiga sub-komponen, yaitu daftar pasien rawat inap, tab formulir
dan jam rawat, serta penjaga izin majemuk.

=== Sub-komponen Daftar Pasien Rawat Inap

Daftar pasien rawat inap pada `ranap_patient_screen.dart` tidak memakai _endpoint_
`GET /ranap` yang lama karena bermasalah pada sisi server. Layar ini memakai kembali
`GET /dokter-patients` dari Komponen Pemeriksaan Pasien dengan penyaring `status_lanjut`
bernilai `Ranap`, sehingga paginasi, pencarian dengan jeda 400 milidetik, dan pembatasan
cakupan dokter langsung berlaku tanpa _endpoint_ baru. Memilih pasien membuka layar detail
yang memuat identitas pasien di bagian atas dan tab tindakan di bawahnya. Selain itu,
kartu pasien pada daftar pasien umum diberi tombol pintasan Tindakan Ranap yang hanya
muncul untuk pasien berstatus rawat inap.

#gambar("../assets/brand/BAB-5/rawat-inap.png",
  caption: [Antarmuka Tindakan Rawat Inap], width: 90%)

=== Sub-komponen Tab Formulir dan Jam Rawat

Tab tindakan disusun pada satu widget, `RanapTindakanTabs`, yang dipakai bersama oleh dua
pintu masuk, yaitu layar tindakan berdasarkan nomor rawat dan layar detail pasien. Setiap
tab dan halamannya dibangun dari satu daftar yang sama, sehingga jumlah tab dan jumlah
halaman tidak mungkin berbeda. Selama data akses belum dimuat, seluruh tab ditampilkan
agar tidak ada tab yang tersembunyi secara keliru. Pada formulir, jam rawat ditampilkan
sebagai jam berjalan pada widget tersendiri.

#kode-sumber(caption: [Jam Rawat Berjalan pada Widget Terpisah], ```dart
@override
void didUpdateWidget(
    covariant RealtimeClockTile oldWidget) {
  super.didUpdateWidget(oldWidget);
  if (oldWidget.manualTime != widget.manualTime) {
    if (widget.manualTime == null) {
      _now = DateTime.now();
      _startClock();
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }
}

void _startClock() {
  _timer?.cancel();
  _timer = Timer.periodic(
      const Duration(seconds: 1), (_) {
    if (!mounted) return;
    setState(() => _now = DateTime.now());
  });
}
```)

Pewaktu diletakkan di dalam `RealtimeClockTile` agar pembaruan setiap detik hanya
membangun ulang widget jam, bukan seluruh formulir beserta daftar centang tindakannya.
Ketika pengguna memilih jam secara manual, pewaktu dihentikan; ketika pengguna kembali ke
waktu otomatis, jam disetel ulang ke waktu saat itu dan pewaktu dijalankan kembali.

=== Sub-komponen Penjaga Izin Majemuk

Operasi baca master tindakan harus terbuka bagi pemegang salah satu dari tiga izin baca.
Rute semula menuliskan ketiga izin dengan pemisah `|`, namun Laravel meneruskan parameter
_middleware_ sebagai satu teks utuh, sehingga tidak ada pengguna yang memiliki izin dengan
nama tersebut dan seluruh permintaan ditolak. _Middleware_ `CheckPermission` diubah agar
menerima beberapa izin yang dipisah koma dan meloloskan pengguna yang memiliki salah
satunya.

#kode-sumber(caption: [Middleware Izin dengan Beberapa Alternatif], ```php
public function handle(Request $request,
    Closure $next, string ...$permissions): Response
{
    $user = $request->user();

    $allowed = $user !== null
        && collect($permissions)->some(
            fn (string $permission) =>
                $user->hasPermission($permission));

    if (! $allowed) {
        return response()->json([
            'status' => 'error',
            'message' => 'Anda tidak memiliki '
                . 'akses untuk tindakan ini.',
        ], 403);
    }

    return $next($request);
}
```)

Rute dengan satu izin tetap berperilaku sama seperti sebelumnya, sehingga perubahan ini
tidak memengaruhi rute lain. Pola inilah yang memungkinkan operasi baca pada Komponen
Tindakan Rawat Jalan menerima salah satu dari tiga izin baca. Bersamaan dengan perubahan
ini, `TindakanSeeder` disesuaikan agar memakai model `Permission` milik sistem RBAC
Hasta Khanza dan menghubungkan izin tindakan rawat inap ke peran dokter dan perawat
melalui `syncWithoutDetaching`.

== Rekapitulasi Implementasi

Seluruh komponen memakai pola implementasi yang sama, yaitu penjagaan akses berlapis
pada server, validasi ganda pada klien dan server, serta pemisahan tanggung jawab antara
lapisan tampilan dan lapisan data. Penjagaan akses berlapis berarti izin pada rute,
cakupan data pada controller, dan penyaringan tampilan pada aplikasi klien dijalankan
secara berurutan, sehingga kegagalan pada satu lapis tidak membuka akses keseluruhan.

Validasi ganda diterapkan karena formulir aplikasi klien dapat mengirim data bertahap,
sedangkan kolom basis data Khanza banyak yang bertipe NOT NULL tanpa nilai default.
Nilai awal pada kelas permintaan, daftar nilai enum tertutup, serta pemeriksaan
keberadaan kode master menjadikan kiriman parsial tetap aman tanpa mengubah skema basis
data yang sudah berjalan. Aplikasi _desktop_ menambah satu lapis ketahanan, yaitu
pencatatan setiap permintaan dan penangkapan pengecualian global, sehingga kegagalan
pada jaringan lokal tetap dapat ditelusuri tanpa menghentikan layanan.

Pemisahan tanggung jawab tampak pada pembagian berkas, yaitu satu kelas layanan untuk
akses data Khanza, satu controller untuk orkestrasi HTTP, satu kelas permintaan untuk
validasi, dan satu rangkaian layar beserta widget pendukung pada aplikasi _mobile_.
Aplikasi _desktop_ mengikuti pola serupa dengan satu kelas klien HTTP, satu layanan
_polling_, satu pengelola notifikasi, dan satu pengelola audio.

Komponen pendukung, yaitu autentikasi, kode darurat _mobile_, notifikasi, blog, laporan,
dan manajemen hak akses, menambahkan dua pola lain. Pola pertama adalah menyimpan data
lebih dahulu sebelum mengirim notifikasi, sehingga alert, notifikasi kustom, dan isi
kotak masuk tetap tercatat beserta hasil pengirimannya meskipun layanan Firebase sedang
terganggu. Pola kedua adalah menjadikan layanan API sebagai satu-satunya tempat
penyimpanan berkas dan data, sehingga web manajemen mengunggah berkas ke layanan API lalu
hanya meneruskan alamatnya, dan media dialirkan melalui satu rute yang selalu
menyertakan header CORS. Nilai yang bergantung pada lingkungan rumah sakit, seperti kunci
enkripsi Khanza dan daftar kode jabatan perawat, ditempatkan pada konfigurasi agar dapat
diubah tanpa merilis ulang kode.
