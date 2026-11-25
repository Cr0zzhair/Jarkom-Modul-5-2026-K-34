# LAPORAN SEMENTARA DAN BUKAN ASELIII RILL 

Dokumentasi script & bukti, disusun **per soal**.
Struktur folder: **`Script/Soal_*/<Client>/<script>.sh`** — soal dulu, lalu node tempat script dijalankan.

> **Soal sabotase (9, 10, 12):** script break (`break_routing.sh`, `break_nat.sh`,
> `break_fw.sh`) **dari asisten**, dijalankan **tanpa dibaca isinya**.
> Script di folder ini = **PEMULIH + verifikasi** (dijalankan setelah break).

---

## Struktur Folder

```
Script/
├── Soal_1/
│   ├── pohon-ip.txt                ← pohon IP ASCII
│   └── prompt-penggambar.md        ← perintah untuk agent gambar
├── Soal_2_3/                       ← router: IP + forwarding + routing
│   ├── Gendo/
│   │   ├── soal23.sh               ← push 17 router (sekali jalan) + self-check
│   │   └── autostart23.sh          ← AUTOSTART: config pulih otomatis saat reload
│   ├── Semua-Router/
│   │   ├── router.sh               ← fallback manual (copy ke tiap router)
│   │   └── verify2.sh              ← cek Soal 2 (di tiap router)
│   ├── Armisael/{armisael-tmp.sh, verify3.sh}
│   ├── Lilith/lilith-tmp.sh
│   ├── Sachiel/sachiel-tmp.sh
│   └── Comm-Net/commnet-tmp.sh     ← IP sementara node uji (Soal 3–5)
├── Soal_4_5/                       ← Gendo: NAT + firewall
│   ├── Gendo/{gendo.sh, verify5.sh}
│   ├── Armisael/verify4.sh
│   └── Lilith/verify4.sh
├── Soal_6/                         ← IP permanen 25 node non-router
│   ├── Gendo/soal6.sh              ← push 25 node + self-check
│   ├── Semua-Node/node.sh          ← fallback manual
│   └── Unit-01/verify6.sh
├── Soal_7/                         ← MAGI listener
│   ├── Magi-Casper/soal7.sh
│   ├── Magi-Balthasar/soal7.sh
│   ├── Magi-Melchior/soal7.sh
│   └── Lilith/verify7.sh
├── Soal_8/                         ← Pen-Pen & Tokyo3-Core
│   ├── Pen-Pen/soal8.sh
│   ├── Tokyo3-Core/soal8.sh
│   └── Lilith/verify8.sh
├── Soal_9/                         ← sabotase routing (Shigeru)
│   ├── Shigeru/soal9.sh            ← pemulih
│   └── Lilith/verify9.sh
├── Soal_10/                        ← sabotase NAT (Misato + Gendo)
│   ├── Misato/soal10.sh            ← pemulih Misato
│   ├── Gendo/soal10.sh             ← pemulih Gendo
│   └── Unit-01/verify10.sh
├── Soal_11/                        ← Casper jadi hantu
│   ├── Magi-Casper/{soal11.sh, verify11.sh}
│   ├── Magi-Balthasar/verify11.sh
│   └── Lilith/verify11.sh
├── Soal_12/                        ← sabotase firewall (Magi-Casper)
│   ├── Magi-Casper/{soal12.sh, verify12.sh}
│   └── Unit-00/verify12.sh
└── README.md
```

Semua script **idempoten** (aman dijalankan ulang).

---

# BABAK 1 — Membangun Geofront

## Soal 1 — VLSM

**Diminta:** bagi prefix dengan VLSM untuk 17 LAN + 16 link, urut terbesar. Tabel network/prefix/gateway/broadcast/IP terpakai/sisa. Gambar pohon IP (jalur Dummy-Plug→Armisael dilingkari). Jelaskan hitungan 1 subnet.

**File script:** tidak ada (murni perhitungan).

**Output:** `VLSM-Modul-5.xlsx` + `Soal_1/pohon-ip.txt` + `Soal_1/prompt-penggambar.md`.

---

## Soal 2 & 3 — IP router + forwarding + routing statis

**Diminta:** beri IP tiap interface router, aktifkan forwarding, routing statis sesedikit mungkin (default ke atas + rute subnet bawah + summarization). Gendo ke NAT1 via DHCP. IP sementara node uji.

**File script:**
- **`Soal_2_3/Gendo/soal23.sh`** ← **cara utama**: copy ke **Gendo**, `bash /root/soal23.sh`.
  Push 17 router paralel via console GNS3 + **self-check** `[OK]/[FAIL]` per router.
- **`Soal_2_3/Gendo/autostart23.sh`** ← **AUTOSTART** (jalankan SEKALI di Gendo):
  menulis `/etc/network/interfaces` di semua 17 router (IP + gateway + `post-up`
  forwarding/rute + Gendo eth0 dhcp & MASQUERADE). Setelah ini, **setiap kali
  node/reload GNS3, router pulih sendiri tanpa script apa pun**.
- `Soal_2_3/Semua-Router/router.sh` ← fallback manual per-router.
- IP sementara node uji (Soal 3–5): `Soal_2_3/{Armisael,Lilith,Sachiel,Comm-Net}/*-tmp.sh`.

**Summarization (di Gendo):**
| Rute ringkas | Mencakup |
|---|---|
| `192.228.4.112/29` | link Yui–Shinji + Yui–Rei |
| `192.228.4.136/29` | link Asuka–Kensuke + Asuka–Ritsuko |
| `192.228.4.80/28` | Monolith + Radar (cabang Shigeru) |

**Verifikasi:**
- Ringkasan otomatis di akhir `soal23.sh`.
- `Soal_2_3/Semua-Router/verify2.sh` → di **tiap router** (ping dua ujung tiap link).
- `Soal_2_3/Armisael/verify3.sh` → di **Armisael** (ping Lilith, Sachiel, Comm-Net).

**Output:** `ip -br` tiap router, ping dua ujung tiap link, Armisael ping Lilith/Sachiel/Comm-Net.

---

## Soal 4 & 5 — NAT + Firewall (Gendo)

**Diminta:** internet seluruh jaringan lewat Gendo (tahan ganti IP NAT1, hanya prefix internal di-NAT, antar-LAN IP asli, DNS jalan). Lalu firewall INPUT/FORWARD DROP + 4 izin + loopback + DHCP.

**File script:**
- `Soal_4_5/Gendo/gendo.sh` → di **Gendo** (sekali jalan: DHCP eth0 + NAT + firewall + counter).
  *(NAT juga ikut persist lewat `autostart23.sh` — lihat Soal 2_3.)*

**Verifikasi:**
- `Soal_4_5/Armisael/verify4.sh` → di **Armisael**; `Soal_4_5/Lilith/verify4.sh` → di **Lilith**.
  Cek: ping `8.8.8.8` + `deb.debian.org`.
- `Soal_4_5/Gendo/verify5.sh` → di **Gendo**. Cek: policy DROP + MASQUERADE.

**Output:** ping internet dari Armisael & Lilith berhasil + counter NAT naik + `iptables -S` di Gendo.

---

## Soal 6 — IP statis permanen 25 node non-router

**Diminta:** IP statis + gateway semua node non-router sesuai glosarium, **bertahan setelah restart**. Bukti: `ip -br` + ping gateway dari Unit-01.

**File script:**
- **`Soal_6/Gendo/soal6.sh`** ← cara utama: di **Gendo**, push 25 node paralel + self-check.
  IP dipasang langsung **dan** ditulis ke `/etc/network/interfaces` (permanen —
  node non-router ikut pulih sendiri setelah reload).
- `Soal_6/Semua-Node/node.sh` ← fallback manual.

**Verifikasi:** `Soal_6/Unit-01/verify6.sh` → di **Unit-01**. Uji persist: stop/start node.

> ⚠️ Urutan Medic mengikuti **tabel host**: Pen-Pen `.194`, Medic-Bay `.195`.

---

## Soal 7 — Membangunkan MAGI

**Diminta:** pasang iptables + netcat-traditional di MAGI lewat `/root/<nama>.sh`, listener: Casper 5000, Balthasar 5000+5001, Melchior 5000. Dari Lilith kirim pesan + tampilkan pesan diterima.

**File script (manual, di node masing-masing):**
- `Soal_7/Magi-Casper/soal7.sh` → di **Magi-Casper** (`nano /root/magi-casper.sh` → paste → `sh /root/magi-casper.sh`)
- `Soal_7/Magi-Balthasar/soal7.sh` → di **Magi-Balthasar**
- `Soal_7/Magi-Melchior/soal7.sh` → di **Magi-Melchior**

**Verifikasi:** `Soal_7/Lilith/verify7.sh` → di **Lilith** (kirim tes ke 4 port). Pesan diterima tampil di console MAGI + `/root/terima-*.log`.

---

## Soal 8 — Kondisi normal Pen-Pen & Tokyo3-Core

**Diminta:** port 80 Pen-Pen menjawab `Welcome to {hostname}`; Tokyo3-Core 80 = `Welcome to {hostname}`, 8080 = `syifa imutz`. Port tak dilayani (22) langsung gagal.

**File script:**
- `Soal_8/Pen-Pen/soal8.sh` → di **Pen-Pen** (`nano /root/pen-pen.sh` → paste → `sh`)
- `Soal_8/Tokyo3-Core/soal8.sh` → di **Tokyo3-Core**

**Verifikasi:** `Soal_8/Lilith/verify8.sh` → di **Lilith** (3 jawaban + port 22 ditolak seketika).

---

# BABAK 2 — Sabotase dan Hantu MAGI

## Soal 9 — break_routing.sh (Shigeru)

**Gejala:** Lilith tidak dapat jawaban dari Armisael, padahal Armisael bisa ping gateway-nya sendiri.
**Analisis:** LAN Monolith sehat (Armisael ↔ gateway jalan); yang putus = **default route Shigeru ke atas** / rute statis palsu → balasan Armisael mati di Shigeru.

**Pemulih:** `Soal_9/Shigeru/soal9.sh` → di **Shigeru** (diagnosis → hapus rute palsu → pulihkan default + rute Radar).
**Verifikasi:** `Soal_9/Lilith/verify9.sh` → di **Lilith** (ping Armisael `192.228.4.83` PASS).

---

## Soal 10 — break_nat.sh (Misato & Gendo)

**Gejala:** Cage tidak bisa internet, Spy normal, Cage→Lilith normal.
**Analisis:** kerusakan di jalur **khusus Cage** (Misato) — rule NAT palsu mengubah alamat sumber Cage jadi di luar prefix internal → tidak cocok dengan masquerade Gendo (`-s 192.228.0.0/21`) → balasan internet tidak kembali. Spy lewat Kaji → aman. Antar-LAN tidak lewat NAT → normal. **Alamat sumber diterjemahkan di GENDO.**

**Pemulih:**
- `Soal_10/Misato/soal10.sh` → di **Misato** (flush tabel nat — Misato bukan router NAT)
- `Soal_10/Gendo/soal10.sh` → di **Gendo** (pulihkan masquerade yang benar)

**Verifikasi:** `Soal_10/Unit-01/verify10.sh` → di **Unit-01** (ping `8.8.8.8` + ping Lilith).

---

## Soal 11 — Casper harus jadi hantu

**Diminta:** tidak ada perangkat boleh ping Casper (termasuk satu switch); Casper tetap bisa ping keluar; TCP 5000 tetap hidup.

**File script:** `Soal_11/Magi-Casper/soal11.sh` → di **Magi-Casper**
(rule `INPUT -p icmp --icmp-type echo-request -j DROP`; balasan ping Casper = echo-reply/ESTABLISHED → lolos; TCP 5000 tak tersentuh).

**Verifikasi:**
- `Soal_11/Magi-Balthasar/verify11.sh` → di **Magi-Balthasar** (ping Casper DITOLAK ✓)
- `Soal_11/Lilith/verify11.sh` → di **Lilith** (ping Casper DITOLAK ✓)
- `Soal_11/Magi-Casper/verify11.sh` → di **Magi-Casper** (ping Balthasar & Lilith BERHASIL ✓)

---

## Soal 12 — break_fw.sh (Magi-Casper)

**Gejala:** Casper tidak bisa ping 8.8.8.8 / apt-get; Unit-00 tidak bisa TCP 5000; ping ke Casper tetap ditolak (benar).
**Analisis:** rule `ESTABLISHED,RELATED` hilang → balasan koneksi keluar ditelan policy DROP; izin TCP 5000 hilang. Ping ke Casper ditolak = Soal 11, dipertahankan.

**Pemulih (hardening tetap):** `Soal_12/Magi-Casper/soal12.sh` → di **Magi-Casper**
(policy INPUT tetap DROP + loopback + ESTABLISHED,RELATED + anti-ping Soal 11 + izin TCP 5000 dari internal).

**Verifikasi:**
- `Soal_12/Magi-Casper/verify12.sh` → di **Magi-Casper** (policy DROP ✓ + anti-ping ✓ + apt-get update ✓)
- `Soal_12/Unit-00/verify12.sh` → di **Unit-00** (nc ke Casper:5000 ✓)

---

## Catatan Teknis

- **Prefix internal:** `192.228.0.0/21` (variabel `INTERNAL` di `gendo.sh` / `soal12.sh`).
- **Node uji:** Armisael `.83`, Lilith `.74`, Sachiel `.130`, Comm-Net `.2`.
- **AUTOSTART** (`Soal_2_3/Gendo/autostart23.sh`, jalankan SEKALI di Gendo):
  - 17 router: IP + forwarding + routing (+ NAT Gendo) pulih **otomatis** setiap reload.
  - 25 node non-router: sudah permanen via `soal6.sh` (`/etc/network/interfaces`).
  - Yang **belum** autostart: firewall Soal 5 (jalankan `gendo.sh` lagi setelah reload)
    dan listener Soal 7–8 (jalankan script node masing-masing).
- **Uji autostart:** stop → start satu router di GNS3 → `ip -br addr` harus terisi sendiri.
- **Hostname:** `router.sh`/`node.sh`/`verify2.sh` baca `$(hostname)`; kalau tidak cocok, `sh <script> <nama>`.
