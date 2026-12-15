# ERD Hasta Khanza per Fitur

Folder ini berisi hasil pemecahan `hasta_khanza_simsvbaru.dbml` (45 tabel SIMRS
Khanza, 73 relasi) menjadi **satu folder per fitur**. Tabel tambahan Hasta Khanza
(`users`, `roles`, `permissions`, pivot RBAC, `device_tokens`, `panic_alerts`,
`notification_logs`, `custom_notifications`, `notifications`, `blogs`,
`report_requests`, `akun_khanza`) ditambahkan dari migration
`hasta-khanza-api-v1/database/migrations`.

Setiap file `.dbml` bersifat **standalone**: tabel inti SIMRS Khanza
(`reg_periksa`, `pasien`, `dokter`, `petugas`, `pegawai`, `jabatan`, `penjab`)
disalin sebagai tabel konteks pada fitur klinis, sehingga seluruh `Ref` di dalam
file menunjuk tabel yang ada di file itu juga. `TableGroup` pada tiap file hanya
memuat tabel milik fitur tersebut.

## Daftar folder

| Folder | Fitur | Tabel fitur | Tabel konteks | Total tabel | Ref | ERD di Bab 4 |
|---|---|---|---:|---:|---:|---|
| `identitas-registrasi/` | Identitas & Registrasi (inti) | 7 | 0 | 7 | 7 | Gambar 4.2 |
| `pemeriksaan-pasien/` | Pemeriksaan Pasien | 2 | 7 | 9 | 11 | Gambar 4.3 |
| `triase-igd/` | Triase IGD | 15 | 7 | 22 | 28 | Gambar 4.4 |
| `kajian-keperawatan-igd/` | Kajian Keperawatan IGD | 5 | 7 | 12 | 14 | Gambar 4.5 |
| `kajian-medis-igd/` | Kajian Medis IGD | 1 | 7 | 8 | 9 | — (di luar ruang lingkup) |
| `resep-obat/` | Resep & Obat | 7 | 7 | 14 | 17 | — (di luar ruang lingkup) |
| `tindakan-rawat-jalan/` | Tindakan Rawat Jalan | 4 | 7 | 11 | 18 | Gambar 4.6 |
| `tindakan-rawat-inap/` | Tindakan Rawat Inap | 4 | 7 | 11 | 18 | Gambar 4.14 |
| `autentikasi-pengguna/` | Autentikasi dan Halaman Pengguna | 4 | 0 | 4 | 3 | Gambar 4.8 |
| `kode-darurat/` | Kode Darurat (Desktop & Mobile) | 4 | 0 | 4 | 3 | Gambar 4.7 & 4.9 |
| `notifikasi-kustom/` | Notifikasi Kustom dan Kotak Masuk | 5 | 0 | 5 | 4 | Gambar 4.10 |
| `blog/` | Blog | 1 | 0 | 1 | 0 | Gambar 4.11 |
| `laporan-permintaan/` | Laporan dan Permintaan | 2 | 0 | 2 | 1 | Gambar 4.12 |
| `manajemen-hak-akses/` | Manajemen Hak Akses dan Pemetaan Akun Khanza | 7 | 2 (`dokter`, `petugas`) | 9 | 7 | Gambar 4.13 |

> Catatan: `kajian-medis-igd` dan `resep-obat` tetap disediakan lengkap sebagai
> `.dbml` karena keduanya bagian dari 45 tabel yang diakses `hasta-khanza-api-v1`,
> meskipun tidak termasuk sebelas komponen yang dibahas di Bab 4–Bab 5 laporan
> magang (dikerjakan anggota tim lain, lihat Batasan Laporan Bab I).

## Relasi logis yang tidak digambar sebagai `Ref`

Beberapa relasi tidak memiliki kunci asing di basis data sehingga ditulis sebagai
catatan pada header/`Note` file terkait dan digambar sebagai garis putus-putus
pada ERD Typst di Bab 4:

- `notifications.source_id` → `panic_alerts.id` atau `custom_notifications.id`
  (ditentukan oleh `notifications.source_type`).
- `akun_khanza.id_user_khanza` (terenkripsi AES) → `dokter.kd_dokter` atau
  `petugas.nip` setelah didekripsi (relasi lintas basis data).

## Cara memakai di dbdiagram.io

1. Buka <https://dbdiagram.io/d>.
2. Pilih folder fitur, salin seluruh isi `<fitur>.dbml`, lalu tempel ke panel kode.
3. Alternatif: **Import → Import DBML** lalu unggah file `.dbml` tersebut.
4. Gunakan **Auto-arrange** kemudian **Export** (PNG/PDF/SQL) bila diperlukan.

## ERD di dalam laporan (Typst)

ERD pada Bab 4 **tidak** memakai gambar hasil ekspor dbdiagram.io. ERD digambar
langsung dengan Typst oleh `../content/chapters/erd/erd.typ` yang membaca file
`.dbml` di folder ini (`read("/erd/<fitur>/<fitur>.dbml")`) lalu menggambar kotak
entitas, kunci, dan relasi. Kolom lengkap tetap tersimpan di `.dbml`; kotak ERD
hanya menampilkan kunci (PK/FK/UQ) dan kolom penting untuk menjaga keterbacaan
pada ukuran kertas A5.

## Regenerasi file `.dbml`

```powershell
cd e:\Magang\LaporanMagang\erd
python _generate_dbml.py
```

Generator membaca master
`../../SIMS_V_BARU_DUMMY_ANALISIS/erd_hasta_khanza/hasta_khanza_simsvbaru.dbml`
lalu menulis ulang seluruh folder `<fitur>/<fitur>.dbml`. Pemetaan fitur ada di
variabel `FITUR` pada `_generate_dbml.py`; definisi tabel tambahan Hasta Khanza
ada di `APP_TABLES` dan `APP_REFS`.
