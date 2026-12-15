// ============================================================
// ERD native Typst — membaca file .dbml di folder /erd/ lalu
// menggambar ERD tanpa alat eksternal (tanpa cetz, tanpa dbdiagram).
//
// Dipakai dari Bab 4:
//   #import "erd/erd.typ": gambar-erd
//   #gambar-erd(
//     caption: [...],
//     dbml: ("/erd/triase-igd/triase-igd.dbml",),
//     baris: (
//       ("master_triase_macam_kasus", "data_triase_igd", "data_triase_igdprimer"),
//       ...
//     ),
//   )
// ============================================================

#let warna-khanza = rgb("#3b5b8c")
#let isi-khanza = rgb("#dfe9f5")
#let warna-app = rgb("#4e6b46")
#let isi-app = rgb("#e3eddf")
#let warna-garis = rgb("#3f3f3f")
#let warna-logis = rgb("#8a6d3b")
#let warna-teks = rgb("#1a1a1a")
#let warna-pk = rgb("#f2f6fb")

// Tabel tambahan Hasta Khanza (header hijau); sisanya tabel SIMRS Khanza (biru).
#let tabel-tambahan = (
  "users", "roles", "permissions", "role_user", "permission_role",
  "permission_user", "device_tokens", "panic_alerts", "notification_logs",
  "custom_notifications", "notifications", "blogs", "report_requests",
  "akun_khanza",
)

// Kolom yang ditampilkan pada kotak ERD per tabel. Bila tidak tercantum,
// dipakai seluruh kolom kunci (PK/FK/UQ) sesuai urutan skema.
#let tampilan = (
  // identitas & registrasi
  reg_periksa: ("no_rawat", "tgl_registrasi", "kd_dokter", "no_rkm_medis", "kd_pj", "status_lanjut"),
  pasien: ("no_rkm_medis", "nm_pasien", "no_ktp", "jk", "tgl_lahir", "kd_pj"),
  dokter: ("kd_dokter", "nm_dokter", "kd_sps", "status"),
  petugas: ("nip", "nama", "kd_jbtn", "status"),
  pegawai: ("id", "nik", "nama", "jbtn"),
  jabatan: ("kd_jbtn", "nm_jbtn"),
  penjab: ("kd_pj", "png_jawab", "nama_perusahaan"),
  // pemeriksaan
  pemeriksaan_ralan: ("no_rawat", "tgl_perawatan", "jam_rawat", "suhu_tubuh", "tensi", "spo2", "kesadaran", "nip"),
  pemeriksaan_ranap: ("no_rawat", "tgl_perawatan", "jam_rawat", "suhu_tubuh", "tensi", "spo2", "kesadaran", "nip"),
  // tindakan
  jns_perawatan: ("kd_jenis_prw", "nm_perawatan", "kd_poli", "tarif_tindakandr", "tarif_tindakanpr", "kd_pj", "status"),
  jns_perawatan_inap: ("kd_jenis_prw", "nm_perawatan", "kd_bangsal", "kelas", "tarif_tindakandr", "tarif_tindakanpr", "kd_pj"),
  rawat_jl_dr: ("no_rawat", "kd_jenis_prw", "kd_dokter", "tgl_perawatan", "jam_rawat", "biaya_rawat", "stts_bayar"),
  rawat_jl_pr: ("no_rawat", "kd_jenis_prw", "nip", "tgl_perawatan", "jam_rawat", "biaya_rawat", "stts_bayar"),
  rawat_jl_drpr: ("no_rawat", "kd_jenis_prw", "kd_dokter", "nip", "tgl_perawatan", "jam_rawat", "biaya_rawat", "stts_bayar"),
  rawat_inap_dr: ("no_rawat", "kd_jenis_prw", "kd_dokter", "tgl_perawatan", "jam_rawat", "biaya_rawat"),
  rawat_inap_pr: ("no_rawat", "kd_jenis_prw", "nip", "tgl_perawatan", "jam_rawat", "biaya_rawat"),
  rawat_inap_drpr: ("no_rawat", "kd_jenis_prw", "kd_dokter", "nip", "tgl_perawatan", "jam_rawat", "biaya_rawat"),
  // triase & keperawatan IGD
  data_triase_igd: ("no_rawat", "tgl_kunjungan", "cara_masuk", "kode_kasus", "tekanan_darah", "nadi", "suhu", "saturasi_o2"),
  data_triase_igdprimer: ("no_rawat", "keluhan_utama", "kebutuhan_khusus", "plan", "tanggaltriase", "nik"),
  data_triase_igdsekunder: ("no_rawat", "anamnesa_singkat", "plan", "tanggaltriase", "nik"),
  master_triase_macam_kasus: ("kode_kasus", "macam_kasus"),
  master_triase_pemeriksaan: ("kode_pemeriksaan", "nama_pemeriksaan"),
  penilaian_awal_keperawatan_igd: ("no_rawat", "tanggal", "informasi", "keluhan_utama", "nyeri", "skala_nyeri", "hasil", "nip"),
  penilaian_awal_keperawatan_igd_masalah: ("no_rawat", "kode_masalah"),
  penilaian_awal_keperawatan_ralan_rencana_igd: ("no_rawat", "kode_rencana"),
  master_masalah_keperawatan_igd: ("kode_masalah", "nama_masalah"),
  master_rencana_keperawatan_igd: ("kode_masalah", "kode_rencana", "rencana_keperawatan"),
  // tabel tambahan Hasta Khanza
  users: ("id", "name", "email", "email_verified_at"),
  roles: ("id", "name"),
  permissions: ("id", "name", "category"),
  role_user: ("role_id", "user_id"),
  permission_role: ("permission_id", "role_id"),
  permission_user: ("permission_id", "user_id"),
  device_tokens: ("id", "user_id", "device_id", "device_type", "is_active"),
  panic_alerts: ("id", "user_id", "location", "gps_coordinates", "audio_path", "code_type", "status", "is_simulation"),
  notification_logs: ("id", "panic_alert_id", "type", "message", "status"),
  custom_notifications: ("id", "sender_id", "title", "target_type", "target_value", "status", "sent_count", "error_message"),
  notifications: ("id", "user_id", "source_type", "source_id", "title", "body", "data", "status"),
  blogs: ("id", "title", "slug", "thumbnail", "status", "published_at"),
  report_requests: ("id", "user_id", "type", "title", "unit_pelapor", "unit_tujuan", "status"),
  akun_khanza: ("id", "user_id", "id_user_khanza"),
)

// ---------------------------------------------------------------------------
// Utilitas umum
// ---------------------------------------------------------------------------

#let _putus(s) = s.replace("_", "_\u{200B}").replace(".", ".\u{200B}").replace("/", "/\u{200B}")

#let _maks(arr) = arr.fold(0mm, (m, v) => if v > m { v } else { m })

// Judul kotak: "_" boleh jadi tempat patah baris; "|" memaksa patah baris.
#let _judul-isi(s) = {
  let bagian = s.split("|")
  let hasil = none
  for b in bagian {
    let c = [#_putus(b)]
    hasil = if hasil == none { c } else { hasil + linebreak() + c }
  }
  hasil
}

// ---------------------------------------------------------------------------
// Parser DBML (cukup untuk sintaks yang dipakai file di folder /erd/)
// ---------------------------------------------------------------------------

#let _dbml-baca(path) = {
  let isi = read(path)
  let baris = isi.split("\n")
  let tabel = (:)
  let refs = ()
  let aktif = none
  let mode-index = false

  for b in baris {
    let l = b.trim()
    if l == "" or l.starts-with("//") or l.starts-with("Note:") {
      // lewati
    } else if l.starts-with("Table ") {
      let m = l.match(regex("^Table\\s+([A-Za-z0-9_]+)\\s*\\{\\s*$"))
      if m != none {
        aktif = m.captures.at(0)
        tabel.insert(aktif, (kolom: (), pk: (), unik: ()))
        mode-index = false
      }
    } else if l.starts-with("TableGroup") {
      aktif = none
      mode-index = false
    } else if l.starts-with("Ref:") {
      let m = l.match(regex("^Ref:\\s+([A-Za-z0-9_]+)\\.([A-Za-z0-9_]+)\\s*([<>-])\\s+([A-Za-z0-9_]+)\\.([A-Za-z0-9_]+)"))
      if m != none {
        refs.push((
          asal: m.captures.at(0),
          kolom-asal: m.captures.at(1),
          operator: m.captures.at(2),
          tujuan: m.captures.at(3),
          kolom-tujuan: m.captures.at(4),
        ))
      }
    } else if aktif != none {
      if l.starts-with("indexes") {
        mode-index = true
      } else if l == "}" {
        if mode-index { mode-index = false } else { aktif = none }
      } else if mode-index {
        let mp = l.match(regex("^\\(([A-Za-z0-9_,\\s]+)\\)\\s*\\[pk\\]"))
        if mp != none {
          let kols = mp.captures.at(0).split(",").map(s => s.trim())
          let t = tabel.at(aktif)
          tabel.insert(aktif, (kolom: t.kolom, pk: t.pk + kols, unik: t.unik))
        }
      } else if not l.ends-with("{") {
        let mk = l.match(regex("^([A-Za-z0-9_]+)\\s+([A-Za-z0-9_]+(?:\\([^)]*\\))?)\\s*(?:\\[(.*)\\])?\\s*$"))
        if mk != none {
          let setelan = mk.captures.at(2)
          let tokens = if setelan == none or setelan == "" { () } else { setelan.split(",").map(s => s.trim()) }
          let t = tabel.at(aktif)
          let kol = (
            nama: mk.captures.at(0),
            tipe: mk.captures.at(1),
            pk: tokens.contains("pk"),
            unik: tokens.contains("unique"),
          )
          tabel.insert(aktif, (kolom: t.kolom + (kol,), pk: t.pk, unik: t.unik))
        }
      }
    }
  }
  (tabel: tabel, refs: refs)
}

// Muat satu atau beberapa DBML lalu gabungkan.
#let _muat(dbml) = {
  let paths = if type(dbml) == str { (dbml,) } else { dbml }
  let tabel = (:)
  let refs = ()
  let sudah = ()
  for p in paths {
    let d = _dbml-baca(p)
    for (nama, info) in d.tabel {
      tabel.insert(nama, info)
    }
    for r in d.refs {
      let kode = r.asal + "|" + r.kolom-asal + "|" + r.operator + "|" + r.tujuan + "|" + r.kolom-tujuan
      if not sudah.contains(kode) {
        sudah.push(kode)
        refs.push(r)
      }
    }
  }
  (tabel: tabel, refs: refs)
}

// Daftar kolom FK (anak) per tabel berdasarkan seluruh Ref.
#let _kumpulan-fk(refs) = {
  let fk = (:)
  for r in refs {
    let lama = fk.at(r.asal, default: ())
    if not lama.contains(r.kolom-asal) {
      fk.insert(r.asal, lama + (r.kolom-asal,))
    }
  }
  fk
}

// ---------------------------------------------------------------------------
// Kotak entitas
// ---------------------------------------------------------------------------

#let _tag-kolom(pk, fk, unik) = {
  if pk and fk { "PK·FK" } else if pk { "PK" } else if fk { "FK" } else if unik { "UQ" } else { "" }
}

#let _kolom-dari-nama(nama, info, fk-list) = {
  let pk = info.pk.contains(nama)
  let unik = false
  for c in info.kolom {
    if c.nama == nama and c.pk { pk = true }
    if c.nama == nama and c.unik { unik = true }
  }
  (tag: _tag-kolom(pk, fk-list.contains(nama), unik), nama: _putus(nama))
}

#let _norm-kotak(entri, lebar-default, tabel-data, fk-map, skala: 1) = {
  let id = none
  let tabel = none
  let judul = none
  let kolom-spec = none
  let anggota = ()
  let lebar = lebar-default
  let jenis-data = none

  if type(entri) == str {
    id = entri
    tabel = entri
    judul = entri
    anggota = (entri,)
  } else {
    tabel = entri.at("tabel", default: none)
    id = entri.at("id", default: tabel)
    judul = entri.at("judul", default: id)
    kolom-spec = entri.at("kolom", default: none)
    anggota = entri.at("anggota", default: if tabel != none { (tabel,) } else { () })
    lebar = entri.at("lebar", default: lebar-default)
    jenis-data = entri.at("jenis", default: none)
  }

  let jenis = jenis-data
  if jenis == none {
    let app = false
    for t in anggota {
      if tabel-tambahan.contains(t) { app = true }
    }
    jenis = if app { "app" } else { "khanza" }
  }

  let info = if tabel != none { tabel-data.at(tabel, default: none) } else { none }
  let fk-list = if tabel != none { fk-map.at(tabel, default: ()) } else { () }
  let kolom = ()

  if kolom-spec != none {
    for item in kolom-spec {
      if type(item) == str {
        if info != none {
          kolom.push(_kolom-dari-nama(item, info, fk-list))
        } else {
          kolom.push((tag: "", nama: _putus(item)))
        }
      } else {
        kolom.push((tag: item.at("tag", default: ""), nama: _putus(item.at("nama", default: ""))))
      }
    }
  } else if info != none {
    let daftar = tampilan.at(tabel, default: none)
    if daftar != none {
      for nama in daftar {
        kolom.push(_kolom-dari-nama(nama, info, fk-list))
      }
    } else {
      // fallback: hanya kolom kunci (PK/FK/UQ)
      for c in info.kolom {
        let pk = c.pk or info.pk.contains(c.nama)
        let fk = fk-list.contains(c.nama)
        let unik = c.unik or info.unik.contains(c.nama)
        if pk or fk or unik {
          kolom.push((tag: _tag-kolom(pk, fk, unik), nama: _putus(c.nama)))
        }
      }
    }
  }

  (id: id, judul: judul, kolom: kolom, anggota: anggota, lebar: lebar, jenis: jenis, skala: skala)
}

#let _kotak-isi(k) = {
  let wrn = if k.jenis == "app" { warna-app } else { warna-khanza }
  let isi = if k.jenis == "app" { isi-app } else { isi-khanza }
  let s = k.skala
  block(width: k.lebar, radius: 1.5pt, stroke: 0.55pt + wrn, fill: white, {
    set par(justify: false, first-line-indent: 0pt, leading: 0.32em, spacing: 0pt)
    block(width: 100%, fill: isi, inset: (x: 2.2pt, y: 1.5pt),
      radius: (top-left: 1.5pt, top-right: 1.5pt),
      text(font: "DejaVu Sans Mono", size: 6pt * s, weight: "bold", fill: rgb("#17324f"), _judul-isi(k.judul)))
    for r in k.kolom {
      block(width: 100%, fill: if r.tag.contains("PK") { warna-pk } else { white },
        inset: (x: 2.2pt, y: 1pt),
        grid(columns: (auto, 1fr), column-gutter: 2pt, align: (left + horizon, left + horizon),
          text(font: "DejaVu Sans Mono", size: 4.5pt * s, weight: "bold",
            fill: if r.tag == "" { white } else { wrn })[#r.tag],
          text(font: "DejaVu Sans Mono", size: 5.5pt * s, fill: warna-teks)[#r.nama]))
    }
  })
}

// ---------------------------------------------------------------------------
// Relasi & geometri
// ---------------------------------------------------------------------------

#let _sisi-otomatis(a, b) = {
  if a.y >= b.y + b.h { ("atas", "bawah") }
  else if b.y >= a.y + a.h { ("bawah", "atas") }
  else if a.x >= b.x + b.w { ("kiri", "kanan") }
  else if b.x >= a.x + a.w { ("kanan", "kiri") }
  else { ("kanan", "kiri") }
}

#let _titik-sisi(p, sisi, geser: 0mm) = {
  if sisi == "atas" { (p.x + p.w / 2 + geser, p.y) }
  else if sisi == "bawah" { (p.x + p.w / 2 + geser, p.y + p.h) }
  else if sisi == "kiri" { (p.x, p.y + p.h / 2 + geser) }
  else { (p.x + p.w, p.y + p.h / 2 + geser) }
}

#let _jalur(titik-a, sisi-a, titik-b, sisi-b, jarak-x, jarak-y) = {
  let ax = titik-a.at(0)
  let ay = titik-a.at(1)
  let bx = titik-b.at(0)
  let by = titik-b.at(1)
  let va = sisi-a == "atas" or sisi-a == "bawah"
  let vb = sisi-b == "atas" or sisi-b == "bawah"
  if va and vb {
    let cy = if sisi-a == "atas" { ay - jarak-y / 2 } else { ay + jarak-y / 2 }
    ((ax, ay), (ax, cy), (bx, cy), (bx, by))
  } else if not va and not vb {
    let cx = if sisi-a == "kanan" { ax + jarak-x / 2 } else { ax - jarak-x / 2 }
    ((ax, ay), (cx, ay), (cx, by), (bx, by))
  } else if va {
    ((ax, ay), (ax, by), (bx, by))
  } else {
    ((ax, ay), (bx, ay), (bx, by))
  }
}

#let _pos-label(titik, sisi, peran: "a") = {
  let x = titik.at(0)
  let y = titik.at(1)
  if sisi == "atas" {
    (if peran == "a" { x + 1.0mm } else { x - 2.9mm }, y - 3.5mm)
  } else if sisi == "bawah" {
    (if peran == "a" { x + 1.0mm } else { x - 2.9mm }, y + 1.0mm)
  } else if sisi == "kiri" {
    (x - 3.7mm, if peran == "a" { y - 2.7mm } else { y + 0.7mm })
  } else {
    (x + 1.1mm, if peran == "a" { y - 2.7mm } else { y + 0.7mm })
  }
}

#let _gambar-garis(titik, logis: false) = {
  let warna = if logis { warna-logis } else { warna-garis }
  let seg = (curve.move(titik.at(0)),)
  for i in range(1, titik.len()) {
    seg.push(curve.line(titik.at(i)))
  }
  if logis {
    curve(stroke: (paint: warna, thickness: 0.55pt, dash: "dashed"), fill: none, ..seg)
  } else {
    curve(stroke: 0.55pt + warna, fill: none, ..seg)
  }
}

#let _label-kardinal(teks) = box(fill: white, inset: 0.2pt,
  text(font: "Times New Roman", size: 5.6pt, weight: "bold", fill: warna-teks)[#teks])

// ---------------------------------------------------------------------------
// Fungsi utama: gambar ERD (figure dengan caption Gambar X.Y)
// ---------------------------------------------------------------------------

#let gambar-erd(
  caption: "",
  dbml: (),
  baris: (),
  lebar: 29.5mm,
  jarak-x: 4.5mm,
  jarak-y: 7mm,
  relasi: (),
  otomatis: true,
  kecuali: (),
  skala: 1,
  pad: 2.6mm,
  lebar-kanvas: 103mm,
  label-bawah: 2mm,
) = {
  figure(
    caption: caption,
    supplement: [Gambar],
    block(width: 100%, breakable: false, {
      set par(justify: false, first-line-indent: 0pt, spacing: 0pt)
      context {
        let data = _muat(dbml)
        let tabel-data = data.tabel
        let fk-map = _kumpulan-fk(data.refs)

        // 1. Normalisasi kotak dan ukur tingginya.
        let baris-data = ()
        for row in baris {
          let rec = ()
          for entri in row {
            if entri == none {
              rec.push(none)
            } else {
              let k = _norm-kotak(entri, lebar, tabel-data, fk-map, skala: skala)
              let isi = _kotak-isi(k)
              let uk = measure(isi)
              rec.push((
                id: k.id,
                isi: isi,
                lebar: uk.width,
                tinggi: uk.height,
                anggota: k.anggota,
              ))
            }
          }
          baris-data.push(rec)
        }

        // 2. Tata letak baris (grid) lalu tentukan posisi tiap kotak.
        let pos = (:)
        let kotak-list = ()
        let kursor-y = pad
        for rec in baris-data {
          let tinggi-baris = _maks(rec.map(r => if r == none { 0mm } else { r.tinggi }))
          let lebar-baris = rec.fold(0mm, (m, r) => {
            if r == none { m + lebar + jarak-x } else { m + r.lebar + jarak-x }
          }) - jarak-x
          let x = pad + (lebar-kanvas - 2 * pad - lebar-baris) / 2
          for r in rec {
            if r == none {
              x = x + lebar + jarak-x
            } else {
              let y = kursor-y + (tinggi-baris - r.tinggi) / 2
              pos.insert(r.id, (x: x, y: y, w: r.lebar, h: r.tinggi))
              kotak-list.push((id: r.id, isi: r.isi, x: x, y: y, w: r.lebar, h: r.tinggi, anggota: r.anggota))
              x = x + r.lebar + jarak-x
            }
          }
          kursor-y = kursor-y + tinggi-baris + jarak-y
        }
        let tinggi-konten = kursor-y - jarak-y + pad + label-bawah

        // 3. Susun daftar relasi: otomatis dari Ref + relasi manual.
        let box-tabel = (:)
        for k in kotak-list {
          for t in k.anggota {
            box-tabel.insert(t, k.id)
          }
        }

        let edges = ()
        if otomatis {
          let terpakai = ()
          for r in data.refs {
            let asal-kunci = r.asal + "." + r.kolom-asal
            if not kecuali.contains(asal-kunci) {
              let dari = box-tabel.at(r.asal, default: none)
              let ke = box-tabel.at(r.tujuan, default: none)
              if dari != none and ke != none and dari != ke {
                let kunci = dari + ">" + ke
                if not terpakai.contains(kunci) {
                  terpakai.push(kunci)
                  edges.push((
                    dari: dari, ke: ke, jenis: "fk",
                    label-dari: if r.operator == "-" { "1" } else { "N" },
                    label-ke: "1",
                    keluar: none, masuk: none,
                  ))
                }
              }
            }
          }
        }
        for m in relasi {
          edges.push((
            dari: m.at("dari"), ke: m.at("ke"),
            jenis: m.at("jenis", default: "fk"),
            label-dari: m.at("label-dari", default: "N"),
            label-ke: m.at("label-ke", default: "1"),
            keluar: m.at("keluar", default: none),
            masuk: m.at("masuk", default: none),
          ))
        }

        // 4. Tentukan sisi keluar/masuk tiap relasi.
        let sisi = ()
        for e in edges {
          let ot = _sisi-otomatis(pos.at(e.dari), pos.at(e.ke))
          sisi.push((
            if e.keluar == none { ot.at(0) } else { e.keluar },
            if e.masuk == none { ot.at(1) } else { e.masuk },
          ))
        }

        // 5. Bagi titik sambungan pada tiap sisi kotak agar tidak bertumpuk.
        let grup = (:)
        for (i, e) in edges.enumerate() {
          let ka = e.dari + "|" + sisi.at(i).at(0)
          let kb = e.ke + "|" + sisi.at(i).at(1)
          grup.insert(ka, grup.at(ka, default: ()) + (i,))
          grup.insert(kb, grup.at(kb, default: ()) + (i,))
        }

        let geser = (:)
        for (kunci, idxs) in grup {
          let bagian = kunci.split("|")
          let id = bagian.at(0)
          let sd = bagian.at(1)
          let vertikal = sd == "atas" or sd == "bawah"
          let n = idxs.len()
          // Urutkan menurut posisi kotak lawan (insertion sort; n kecil).
          let mentah = idxs.map(i => {
            let e = edges.at(i)
            let lawan = if e.dari == id { e.ke } else { e.dari }
            let pl = pos.at(lawan)
            (i: i, koord: if vertikal { pl.x + pl.w / 2 } else { pl.y + pl.h / 2 })
          })
          let urut = ()
          for item in mentah {
            let baru = ()
            let masuk = false
            for lama in urut {
              if not masuk and item.koord < lama.koord {
                baru.push(item)
                masuk = true
              }
              baru.push(lama)
            }
            if not masuk { baru.push(item) }
            urut = baru
          }
          let jarak-slot = if vertikal { 4.2mm } else { 3.4mm }
          for (j, item) in urut.enumerate() {
            let g = (j - (n - 1) / 2) * jarak-slot
            let e = edges.at(item.i)
            let akhiran = if e.dari == id { "a" } else { "b" }
            geser.insert(str(item.i) + akhiran, g)
          }
        }

        // 6. Hitung titik dan jalur tiap relasi.
        let data-edge = ()
        for (i, e) in edges.enumerate() {
          let sa = sisi.at(i).at(0)
          let sb = sisi.at(i).at(1)
          let ga = geser.at(str(i) + "a", default: 0mm)
          let gb = geser.at(str(i) + "b", default: 0mm)
          let ta = _titik-sisi(pos.at(e.dari), sa, geser: ga)
          let tb = _titik-sisi(pos.at(e.ke), sb, geser: gb)
          data-edge.push((
            titik: _jalur(ta, sa, tb, sb, jarak-x, jarak-y),
            logis: e.jenis == "logis",
            la: _pos-label(ta, sa, peran: "a"),
            lb: _pos-label(tb, sb, peran: "b"),
            label-a: e.label-dari,
            label-b: e.label-ke,
          ))
        }

        // 7. Gambar: garis di belakang, kotak di tengah, label di depan.
        block(width: lebar-kanvas, height: tinggi-konten, {
          for de in data-edge {
            place(top + left, dx: 0mm, dy: 0mm, _gambar-garis(de.titik, logis: de.logis))
          }
          for k in kotak-list {
            place(top + left, dx: k.x, dy: k.y, k.isi)
          }
          for de in data-edge {
            place(top + left, dx: de.la.at(0), dy: de.la.at(1), _label-kardinal(de.label-a))
            place(top + left, dx: de.lb.at(0), dy: de.lb.at(1), _label-kardinal(de.label-b))
          }
        })
      }
    })
  )
}

      }
    })
  )
}




