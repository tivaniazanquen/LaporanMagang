'''Generator DBML per fitur untuk Laporan Magang Hasta Khanza.

Membaca master DBML hasil ekstraksi dump Khanza:
  ../../SIMS_V_BARU_DUMMY_ANALISIS/erd_hasta_khanza/hasta_khanza_simsvbaru.dbml
lalu memecahnya menjadi folder per fitur di dalam folder ini (erd/<fitur>/<fitur>.dbml).

Tabel tambahan Hasta Khanza (users, roles, permissions, pivot RBAC, device_tokens,
panic_alerts, notification_logs, custom_notifications, notifications, blogs,
report_requests, akun_khanza) ditulis manual di file ini berdasarkan migration
hasta-khanza-api-v1/database/migrations, karena tidak ada di dump Khanza.

Jalankan:
  python _generate_dbml.py
'''
import os
import re

BASE = os.path.dirname(os.path.abspath(__file__))
MASTER = os.path.normpath(os.path.join(
    BASE, '..', '..', 'SIMS_V_BARU_DUMMY_ANALISIS', 'erd_hasta_khanza',
    'hasta_khanza_simsvbaru.dbml'))

NL = chr(10)

# ---------------------------------------------------------------------------
# Tabel tambahan Hasta Khanza (dari migration Laravel). Format mengikuti
# konvensi master DBML: tipe dinormalkan, ENUM ditulis di note, tanpa DEFAULT.
# ---------------------------------------------------------------------------

APP_TABLES = {}

APP_TABLES['users'] = '''Table users {
  id char(36) [pk, not null]
  name varchar(255) [not null]
  email varchar(255) [unique, not null]
  email_verified_at timestamp
  password varchar(255) [not null]
  remember_token varchar(100)
  created_at timestamp
  updated_at timestamp

  Note: 'Akun seluruh pengguna aplikasi Hasta Khanza; PK UUID.'
}'''

APP_TABLES['roles'] = '''Table roles {
  id char(36) [pk, not null]
  name varchar(255) [unique, not null]
  created_at timestamp
  updated_at timestamp

  Note: 'Master peran RBAC; name unik.'
}'''

APP_TABLES['permissions'] = '''Table permissions {
  id char(36) [pk, not null]
  name varchar(255) [unique, not null]
  category varchar(255) [note: 'Kategori modul izin, mis. user, rbac, code-red, blog; diberi indeks.']
  created_at timestamp
  updated_at timestamp

  Note: 'Master izin RBAC dengan pola aksi-sumber_daya.'
}'''

APP_TABLES['role_user'] = '''Table role_user {
  role_id char(36) [pk, not null]
  user_id char(36) [pk, not null]

  Note: 'Penghubung banyak-ke-banyak roles-users; PK komposit.'
}'''

APP_TABLES['permission_role'] = '''Table permission_role {
  permission_id char(36) [pk, not null]
  role_id char(36) [pk, not null]

  Note: 'Penghubung banyak-ke-banyak permissions-roles; PK komposit.'
}'''

APP_TABLES['permission_user'] = '''Table permission_user {
  permission_id char(36) [pk, not null]
  user_id char(36) [pk, not null]

  Note: 'Izin langsung milik pengguna; PK komposit.'
}'''

APP_TABLES['device_tokens'] = '''Table device_tokens {
  id bigint [pk, not null, note: 'Auto increment']
  user_id char(36) [note: 'Kunci asing ke users.id; diberi indeks.']
  device_id varchar(255) [unique, not null]
  device_token text [not null]
  device_type varchar(255) [note: 'android, ios, atau web']
  device_name varchar(255)
  is_active tinyint(1) [not null, note: 'Bawaan 1; diberi indeks.']
  created_at timestamp
  updated_at timestamp

  Note: 'Token Firebase Cloud Messaging per perangkat; device_id unik.'
}'''

APP_TABLES['panic_alerts'] = '''Table panic_alerts {
  id char(36) [pk, not null]
  user_id char(36) [not null]
  location varchar(255) [not null]
  gps_coordinates varchar(255)
  audio_path varchar(255)
  code_type varchar(255) [not null, note: 'RED atau BLUE']
  status varchar [not null, note: 'ENUM: AKTIF, NONAKTIF, DITANGANI, SELESAI, DIBATALKAN']
  is_simulation tinyint(1)
  created_at timestamp
  updated_at timestamp

  Note: 'Kode darurat RED/BLUE dari aplikasi mobile maupun desktop; PK UUID.'
}'''

APP_TABLES['notification_logs'] = '''Table notification_logs {
  id char(36) [pk, not null]
  panic_alert_id char(36) [not null]
  type varchar(255) [not null]
  message text [not null]
  status varchar(255) [not null, note: 'SENT atau FAILED; bawaan SENT']
  created_at timestamp
  updated_at timestamp

  Note: 'Hasil pengiriman FCM untuk setiap panic alert.'
}'''

APP_TABLES['custom_notifications'] = '''Table custom_notifications {
  id char(36) [pk, not null]
  sender_id char(36) [not null]
  title varchar(150) [not null]
  body text [not null]
  target_type varchar [not null, note: 'ENUM: user, group']
  target_value varchar(100) [not null]
  status varchar [not null, note: 'ENUM: pending, sent, failed']
  sent_count int [not null, note: 'Bawaan 0; jumlah perangkat penerima.']
  error_message text
  created_at timestamp
  updated_at timestamp

  Note: 'Notifikasi kustom yang dikirim admin.'
}'''

APP_TABLES['notifications'] = '''Table notifications {
  id char(36) [pk, not null]
  user_id char(36) [not null]
  source_type varchar(30) [not null, note: 'code_red, code_blue, atau custom']
  source_id char(36) [not null, note: 'ID baris pada panic_alerts atau custom_notifications; tanpa kunci asing.']
  title varchar(255) [not null]
  body text [not null]
  data json
  status varchar(10) [not null, note: 'ENUM: unread, read; bawaan unread']
  created_at timestamp
  updated_at timestamp

  Note: 'Kotak masuk per pengguna; source_type menentukan tabel asal source_id.'
}'''

APP_TABLES['blogs'] = '''Table blogs {
  id char(36) [pk, not null]
  title varchar(255) [not null]
  slug varchar(255) [unique, not null]
  thumbnail varchar(255)
  content longtext [not null]
  status varchar [not null, note: 'ENUM: draft, published; bawaan draft']
  published_at timestamp
  created_at timestamp
  updated_at timestamp

  Note: 'Artikel informasi kesehatan.'
}'''

APP_TABLES['report_requests'] = '''Table report_requests {
  id char(36) [pk, not null]
  user_id char(36) [not null]
  type varchar [not null, note: 'ENUM: pengaduan_bug, request_fitur, lainnya; bawaan lainnya']
  title varchar(150) [not null]
  description text [not null]
  screenshot_path varchar(255)
  unit_pelapor varchar(100) [not null]
  unit_tujuan varchar(100) [not null]
  status varchar [not null, note: 'ENUM: open, in_progress, resolved, closed; bawaan open']
  created_at timestamp
  updated_at timestamp

  Note: 'Pengaduan bug, permintaan fitur, dan laporan lain dari petugas.'
}'''

APP_TABLES['akun_khanza'] = '''Table akun_khanza {
  id char(36) [pk, not null]
  user_id char(36) [not null]
  id_user_khanza varchar(255) [unique, not null, note: 'Khanza.user.id_user terenkripsi AES (base64).']
  created_at timestamp
  updated_at timestamp

  Note: 'Pemetaan pengguna Hasta Khanza ke akun Khanza; satu pengguna satu pemetaan (dijaga validasi layanan API). Relasi logis: id_user_khanza didekripsi lalu dicocokkan ke dokter.kd_dokter atau petugas.nip.'
}'''

APP_REFS = [
    'Ref: role_user.role_id > roles.id',
    'Ref: role_user.user_id > users.id',
    'Ref: permission_role.permission_id > permissions.id',
    'Ref: permission_role.role_id > roles.id',
    'Ref: permission_user.permission_id > permissions.id',
    'Ref: permission_user.user_id > users.id',
    'Ref: device_tokens.user_id > users.id',
    'Ref: panic_alerts.user_id > users.id',
    'Ref: notification_logs.panic_alert_id > panic_alerts.id',
    'Ref: custom_notifications.sender_id > users.id',
    'Ref: notifications.user_id > users.id',
    'Ref: report_requests.user_id > users.id',
    'Ref: akun_khanza.user_id > users.id',
]

# ---------------------------------------------------------------------------
# Pemetaan fitur. `tabel` = tabel milik fitur (masuk TableGroup),
# `konteks` = tabel inti SIMRS Khanza yang disalin agar file standalone.
# ---------------------------------------------------------------------------

CORE = ['reg_periksa', 'pasien', 'dokter', 'petugas', 'pegawai', 'jabatan', 'penjab']

TRIASE = [
    'data_triase_igd', 'data_triase_igdprimer', 'data_triase_igdsekunder',
    'data_triase_igddetail_skala1', 'data_triase_igddetail_skala2',
    'data_triase_igddetail_skala3', 'data_triase_igddetail_skala4',
    'data_triase_igddetail_skala5', 'master_triase_macam_kasus',
    'master_triase_pemeriksaan', 'master_triase_skala1', 'master_triase_skala2',
    'master_triase_skala3', 'master_triase_skala4', 'master_triase_skala5',
]

KEPERAWATAN = [
    'penilaian_awal_keperawatan_igd', 'penilaian_awal_keperawatan_igd_masalah',
    'penilaian_awal_keperawatan_ralan_rencana_igd', 'master_masalah_keperawatan_igd',
    'master_rencana_keperawatan_igd',
]

RESEP = [
    'resep_obat', 'resep_dokter', 'resep_dokter_racikan',
    'resep_dokter_racikan_detail', 'detail_pemberian_obat', 'databarang',
    'metode_racik',
]

FITUR = [
    {
        'slug': 'identitas-registrasi',
        'judul': 'Identitas & Registrasi',
        'tabel': CORE,
        'konteks': [],
        'catatan': 'Tabel inti SIMRS Khanza; konteks bagi fitur klinis lainnya.',
    },
    {
        'slug': 'pemeriksaan-pasien',
        'judul': 'Pemeriksaan Pasien',
        'tabel': ['pemeriksaan_ralan', 'pemeriksaan_ranap'],
        'konteks': CORE,
    },
    {
        'slug': 'triase-igd',
        'judul': 'Triase IGD',
        'tabel': TRIASE,
        'konteks': CORE,
    },
    {
        'slug': 'kajian-keperawatan-igd',
        'judul': 'Kajian Keperawatan IGD',
        'tabel': KEPERAWATAN,
        'konteks': CORE,
    },
    {
        'slug': 'kajian-medis-igd',
        'judul': 'Kajian Medis IGD',
        'tabel': ['penilaian_medis_igd'],
        'konteks': CORE,
        'catatan': 'Fitur di luar ruang lingkup Bab 4 laporan magang (dikerjakan anggota tim lain), tetap disediakan sebagai DBML.',
    },
    {
        'slug': 'resep-obat',
        'judul': 'Resep & Obat',
        'tabel': RESEP,
        'konteks': CORE,
        'catatan': 'Fitur di luar ruang lingkup Bab 4 laporan magang (dikerjakan anggota tim lain), tetap disediakan sebagai DBML.',
    },
    {
        'slug': 'tindakan-rawat-jalan',
        'judul': 'Tindakan Rawat Jalan',
        'tabel': ['jns_perawatan', 'rawat_jl_dr', 'rawat_jl_pr', 'rawat_jl_drpr'],
        'konteks': CORE,
    },
    {
        'slug': 'tindakan-rawat-inap',
        'judul': 'Tindakan Rawat Inap',
        'tabel': ['jns_perawatan_inap', 'rawat_inap_dr', 'rawat_inap_pr', 'rawat_inap_drpr'],
        'konteks': CORE,
    },
    {
        'slug': 'autentikasi-pengguna',
        'judul': 'Autentikasi dan Halaman Pengguna',
        'tabel': ['users', 'roles', 'role_user', 'device_tokens'],
        'konteks': [],
    },
    {
        'slug': 'kode-darurat',
        'judul': 'Kode Darurat (Desktop Emergency Code dan Mobile)',
        'tabel': ['users', 'panic_alerts', 'notification_logs', 'notifications'],
        'konteks': [],
        'catatan': 'Relasi logis tanpa kunci asing: notifications.source_id -> panic_alerts.id (ditentukan oleh notifications.source_type).',
    },
    {
        'slug': 'notifikasi-kustom',
        'judul': 'Notifikasi Kustom dan Kotak Masuk',
        'tabel': ['users', 'device_tokens', 'custom_notifications', 'notifications', 'panic_alerts'],
        'konteks': [],
        'catatan': 'Relasi logis tanpa kunci asing: notifications.source_id -> custom_notifications.id atau panic_alerts.id (ditentukan oleh notifications.source_type).',
    },
    {
        'slug': 'blog',
        'judul': 'Blog',
        'tabel': ['blogs'],
        'konteks': [],
    },
    {
        'slug': 'laporan-permintaan',
        'judul': 'Laporan dan Permintaan',
        'tabel': ['users', 'report_requests'],
        'konteks': [],
    },
    {
        'slug': 'manajemen-hak-akses',
        'judul': 'Manajemen Hak Akses dan Pemetaan Akun Khanza',
        'tabel': ['users', 'roles', 'permissions', 'role_user', 'permission_role',
                  'permission_user', 'akun_khanza'],
        'konteks': ['dokter', 'petugas'],
        'catatan': 'Relasi logis lintas basis data: akun_khanza.id_user_khanza didekripsi lalu dicocokkan ke dokter.kd_dokter atau petugas.nip (tanpa kunci asing).',
    },
]

REF_RE = re.compile(r'^Ref:\s+([A-Za-z0-9_]+)\.(?:[A-Za-z0-9_]+)\s*[<>-]\s+([A-Za-z0-9_]+)\.')


def baca_master():
    for enc in ('utf-8', 'utf-8-sig', 'cp1252', 'latin-1'):
        try:
            with open(MASTER, encoding=enc) as fh:
                return fh.read()
        except UnicodeDecodeError:
            continue
    raise SystemExit('Gagal membaca ' + MASTER)


def parse_master(teks):
    baris = teks.split('\n')
    blocks = {}
    refs = []
    i = 0
    n = len(baris)
    while i < n:
        line = baris[i]
        m = re.match(r'^Table\s+([A-Za-z0-9_]+)\s*\{\s*$', line.strip())
        if m:
            nama = m.group(1)
            isi = [line.rstrip()]
            i += 1
            while i < n:
                isi.append(baris[i].rstrip())
                if baris[i].rstrip() == '}':
                    break
                i += 1
            blocks[nama] = '\n'.join(isi)
            i += 1
            continue
        if line.strip().startswith('Ref:'):
            refs.append(line.strip())
        i += 1
    return blocks, refs


def endpoint_tabel(ref):
    m = REF_RE.match(ref)
    if not m:
        return None
    return m.group(1), m.group(2)


def tulis_fitur(blocks, master_refs, fitur):
    nama_tabel = fitur['tabel'] + fitur['konteks']
    semua_blok = {}
    semua_blok.update(blocks)
    semua_blok.update(APP_TABLES)

    hilang = [t for t in nama_tabel if t not in semua_blok]
    if hilang:
        raise SystemExit('Tabel tidak ditemukan untuk ' + fitur['slug'] + ': ' + ', '.join(hilang))

    himpunan = set(nama_tabel)
    refs = []
    for r in list(master_refs) + list(APP_REFS):
        ep = endpoint_tabel(r)
        if ep and ep[0] in himpunan and ep[1] in himpunan:
            refs.append(r)
    refs = list(dict.fromkeys(refs))

    header = [
        '// ERD Hasta Khanza - ' + fitur['judul'],
        '// Sumber  : hasta_khanza_simsvbaru.dbml (split per fitur) + migration Laravel',
        '// Tabel   : ' + str(len(nama_tabel)) + ' tabel (' + str(len(fitur['tabel']))
        + ' tabel fitur + ' + str(len(fitur['konteks'])) + ' tabel konteks)',
        '// Ref     : ' + str(len(refs)) + ' relasi kunci asing',
        '// Pakai   : buka https://dbdiagram.io/d lalu tempel seluruh isi file ini.',
    ]
    catat = fitur.get('catatan', '')
    if catat:
        header.append('// Catatan : ' + catat)
    else:
        header.append('// Catatan : FK ke tabel di luar file ini tidak digambar.')
    isi = list(header)
    isi.append('')

    for nama in fitur['tabel']:
        isi.append(semua_blok[nama])
        isi.append('')
    if fitur['konteks']:
        isi.append('// ---------------- Tabel konteks inti SIMRS Khanza ----------------')
        isi.append('')
        for nama in fitur['konteks']:
            isi.append(semua_blok[nama])
            isi.append('')

    if refs:
        isi.append('// ---------------- Relasi ----------------')
        isi.append('')
        for r in refs:
            isi.append(r)
        isi.append('')

    grup = fitur['slug'].replace('-', '_')
    isi.append('TableGroup ' + grup + ' {')
    for nama in fitur['tabel']:
        isi.append('  ' + nama)
    isi.append('}')
    isi.append('')

    folder = os.path.join(BASE, fitur['slug'])
    os.makedirs(folder, exist_ok=True)
    path = os.path.join(folder, fitur['slug'] + '.dbml')
    with open(path, 'w', encoding='utf-8', newline='\n') as fh:
        fh.write('\n'.join(isi))
    return path, len(nama_tabel), len(refs)


def main():
    teks = baca_master()
    blocks, master_refs = parse_master(teks)
    print('Master DBML     :', MASTER)
    print('Tabel master    :', len(blocks))
    print('Ref master      :', len(master_refs))
    print('')
    total_tabel = 0
    for fitur in FITUR:
        path, jml_tabel, jml_ref = tulis_fitur(blocks, master_refs, fitur)
        total_tabel += jml_tabel
        print('{:<26} {:>3} tabel  {:>3} ref  -> {}'.format(fitur['slug'], jml_tabel, jml_ref, path))
    print('')
    print('Selesai. Total tabel tertulis (termasuk duplikasi konteks):', total_tabel)


if __name__ == '__main__':
    main()




