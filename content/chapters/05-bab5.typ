// ============================================================
// BAB V IMPLEMENTASI SISTEM
// Potongan kode dibungkus #kode-sumber() agar otomatis masuk
// DAFTAR KODE SUMBER. Sumber: hasta-khanza-mobile,
// hasta-khanza-api-v1, hasta-khanza-red-blue-code-desktop.
// Kutipan diringkas: hanya bagian berisi keputusan inti yang
// ditampilkan, baris panjang dipecah di titik potong yang sah.
// ============================================================

#import "../../template/lib.typ": *

= IMPLEMENTASI SISTEM

Tahap implementasi merupakan penerjemahan hasil analisis dan perancangan pada Bab IV
menjadi kode program yang dapat dijalankan. Implementasi yang diuraikan pada bab ini
mencakup empat komponen Aplikasi Hasta Khanza, yaitu Komponen Pemeriksaan Pasien,
Komponen Instalasi Gawat Darurat, Komponen Tindakan Rawat Jalan, dan Komponen Aplikasi
Desktop Emergency Code.

Ketiga komponen pertama tersusun atas dua lapisan yang saling berpasangan. Lapisan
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

Pemisahan tanggung jawab tersebut konsisten pada keempat komponen. Baik aplikasi
_mobile_ maupun aplikasi _desktop_ tidak pernah menulis langsung ke basis data Khanza,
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
      table.header(
        [*No*], [*Komponen*], [*Sub-komponen*],
      ),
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

#figure(
  caption: [Matriks Izin Akses Komponen Pemeriksaan Pasien],
  table(
    columns: (1.4fr, 1.5fr, 1fr),
    align: (left, left, left),
    [*Operasi*], [*Izin*], [*Penerima*],
    [Lihat daftar dan detail], [`read-doctor-patient`], [dokter, perawat],
    [Lihat riwayat pemeriksaan], [`read-doctor-patient`], [dokter, perawat],
    [Buat pemeriksaan], [`create-doctor-patient`], [dokter, perawat],
  ),
)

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

#figure(
  caption: [Matriks Izin Akses Komponen IGD],
  table(
    columns: (1.5fr, 1.6fr, 1fr),
    align: (left, left, left),
    [*Operasi*], [*Penjaga*], [*Penerima*],
    [Lihat daftar dan detail pasien], [`read-igd`], [pemegang izin],
    [Baca kajian keperawatan], [`read-igd-keperawatan`], [dokter, perawat],
    [Baca triase], [`read-igd-triase`], [dokter, perawat],
    [Tulis kajian keperawatan], [`role:dokter,perawat`], [dokter, perawat],
    [Tulis triase], [`role:dokter,perawat`], [dokter, perawat],
  ),
)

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

#figure(
  caption: [Matriks Izin Akses Komponen Tindakan Rawat Jalan],
  table(
    columns: (1.3fr, 1.7fr, 1fr),
    align: (left, left, left),
    [*Operasi*], [*Izin*], [*Penerima*],
    [Baca master dan picker], [`read-tindakan-ralan-*`], [dokter, petugas],
    [Formulir dokter], [`create-tindakan-ralan-dokter`], [dokter],
    [Formulir petugas], [`create-tindakan-ralan-petugas`], [petugas],
    [Formulir dokter dan petugas], [`create-tindakan-ralan-dokter-petugas`], [dokter, petugas],
    [Riwayat per jenis], [`read-tindakan-ralan-{jenis}`], [pemegang izin],
    [Ubah dan hapus], [`update-tindakan-ralan-{jenis}`], [pemegang izin],
  ),
)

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

== Rekapitulasi Implementasi

Keempat komponen memakai pola implementasi yang sama, yaitu penjagaan akses berlapis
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
