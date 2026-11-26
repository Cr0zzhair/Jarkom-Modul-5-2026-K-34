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
├── Soal_13/                        ← Brankas Balthasar (whitelist 5000/5001)
│   ├── Magi-Balthasar/soal13.sh    ← rule iptables di Balthasar
│   └── uji/verify13.sh             ← copy ke Unit-01, Lilith, Melchior
├── Soal_14/                        ← jam kunjungan Pen-Pen (time-based)
│   ├── Pen-Pen/soal14.sh           ← rule iptables -m time di Pen-Pen
│   └── uji/verify14.sh             ← copy ke Unit-01, Lilith, Spy
├── Soal_15/                        ← rate-limit ping Tokyo3-Core
│   ├── Tokyo3-Core/{soal15.sh, counter15.sh}
│   └── uji/verify15.sh             ← copy ke Lilith
├── Soal_16/                        ← log + tolak scan port (Dummy-Plug→Core)
│   ├── Tokyo3-Core/{soal16.sh, counter16.sh}
│   └── uji/verify16.sh             ← copy ke Dummy-Plug
├── Soal_17/                        ← sihir hitam: DNAT Casper→Zeruel ke Pen-Pen
│   ├── Fuyutsuki/{soal17.sh, conntrack17.sh}   ← soal17 = sekali jalan (DNS+DNAT+tool)
│   ├── Pen-Pen/listener17.sh       ← paste juga di Zeruel (file sama)
│   ├── Zeruel/listener17.sh
│   └── Casper/kirim17.sh
├── Soal_19/                        ← isolasi Armisael dua arah (Shigeru+node)
│   ├── Shigeru/soal19.sh           ← utama: isolasi di ROUTER
│   ├── Armisael/armisael19.sh      ← blokir jalur L2 (gateway & Zeruel)
│   └── uji/{verify19-zeruel.sh, verify19-lilith.sh}
├── Soal_20/                        ← uji kebakaran (3 node, backup/destroy/restore x2)
│   ├── Gendo/soal20.sh             ← + pulih rute via /root/gendo.sh otomatis
│   ├── Magi-Casper/soal20.sh
│   ├── Tokyo3-Core/soal20.sh
│   └── uji/{verify20-casper.sh, verify20-tokyo3.sh, cek20.sh}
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
  _(NAT juga ikut persist lewat `autostart23.sh` — lihat Soal 2_3.)_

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

# BABAK 3 — Mengamankan MAGI dan Zona Sensitif

## Soal 13 — Brankas Balthasar

**Diminta:** hanya Casper + semua Pilot yang boleh TCP 5000/5001 ke Balthasar; node lain (termasuk satu switch) **langsung ditolak** (bukan timeout); traffic lain tak terganggu; Balthasar tetap bisa ping 8.8.8.8.

**File script:**

- `Soal_13/Magi-Balthasar/soal13.sh` → di **Magi-Balthasar**
  (rule INPUT: ESTABLISHED,RELATED → whitelist TCP 5000/5001 untuk Casper `.58`
    - Unit-01/02/00 `.66/.67/.68` + Sachiel `.3.130` → sisanya
      `REJECT --reject-with tcp-reset`. Tanpa policy DROP.)

**Verifikasi:** `Soal_13/uji/verify13.sh` → copy ke **Unit-01** (sukses),
**Lilith** & **Melchior** (ditolak seketika; exit code + durasi membedakan
REJECT vs DROP). Bukti tambahan: `ping -c2 8.8.8.8` di Balthasar.

**Output:** nc Unit-01 → 5000/5001 sukses; nc Lilith & Melchior → `Connection refused` seketika.

---

## Soal 14 — Jam kunjungan sang pinguin

**Diminta:** ping & TCP 80 ke Pen-Pen dibatasi jadwal: Pilot 08.00–16.00 WIB (Sen–Jum), Staf (Lilith, Adam) 17.00–23.00 WIB (tiap hari), Dummy System (Entry-Plug, Dummy-Plug, Spy) selalu ditolak, Lainnya bebas. Jam komputer TIDAK diubah.

**File script:**

- `Soal_14/Pen-Pen/soal14.sh` → di **Pen-Pen**
  (jadwal WIB di variabel `PILOT_START/STOP/DAYS`, `STAF_START/STOP` atas script,
  dikonversi otomatis ke UTC −7 jam untuk `-m time --utc`. Urutan INPUT:
  ESTABLISHED → Dummy selalu REJECT → window Pilot → window Staf →
  Pilot/Staf di luar jam REJECT. **Flush INPUT tiap dijalankan** —
  ubah variabel → `sh soal14.sh` lagi untuk uji cocok/tidak-cocok.)

**Verifikasi:** `Soal_14/uji/verify14.sh` → copy ke **Unit-01**, **Lilith**, **Spy**.
Ping Pen-Pen lalu cocokkan dengan jadwal + hari (default jadwal resmi; bisa
`sh verify14.sh <p_start> <p_stop> <s_start> <s_stop>` saat variabel diubah).

**Output:** dua kondisi uji (jadwal cocok vs tidak) — PASS di ketiga node.

---

## Soal 15 — Banjir ping di pusat komando

**Diminta:** Tokyo3-Core menjawab maksimal 5 ping/detik, kelebihan dibuang; ping di bawah batas & ping keluar dari Tokyo3-Core sendiri tak dibatasi.

**File script:**

- `Soal_15/Tokyo3-Core/soal15.sh` → di **Tokyo3-Core** _(v2: rule limit ping
  di ATAS ESTABLISHED — conntrack menganggap echo-request lanjutan sesi ping
  sebagai ESTABLISHED, kalau ESTABLISHED di atas, limit tak pernah dicocokkan)_
  (INPUT: `echo-request -m limit 5/sec --limit-burst 5 ACCEPT`
  → `echo-request DROP` → `ESTABLISHED,RELATED ACCEPT`. Hanya echo-request arah masuk;
  fallback `-m recent` bila modul limit tak tersedia.)
- `Soal_15/Tokyo3-Core/counter15.sh` → di **Tokyo3-Core** (baca counter rule
  DROP — jalankan sebelum & sesudah flood, angka pkts harus naik).

**Verifikasi:** `Soal_15/uji/verify15.sh` → di **Lilith**:
`ping -i 0.1 -c50` sebagian hilang, lalu 3× ping biasa (jeda ≥3 dtk) semuanya berhasil.

**Output:** ping rapat hilang sebagian + counter DROP naik + ping normal 3/3 PASS.

**Urutan menjalankan (semua wajib ada buktinya):**

1. `sh /root/soal15.sh` di **Tokyo3-Core** → pasang rule limit (lihat `MODE terpasang`)
2. `sh /root/counter15.sh` di **Tokyo3-Core** → catat angka **pkts** baris DROP (baseline, mis. 0)
3. `sh /root/verify15.sh` di **Lilith** → flood `ping -i 0.1 -c50 192.228.4.106` sebagian hilang + 3× ping biasa 3/3 PASS
4. `sh /root/counter15.sh` di **Tokyo3-Core** (lagi) → **pkts baris DROP NAIK** ≈ jumlah paket hilang

> `counter15.sh` hanyalah alat bukti: menunjukkan paket yang hilang saat flood
> memang dibuang oleh rule DROP kita (counter naik), bukan hilang karena sebab lain.
> Screenshot counter sebelum/sesudah flood → lampiran laporan.

> **Hasil uji (sudah dijalankan):** flood `ping -i 0.1 -c50 192.228.4.106` dari
> Lilith → **50 kirim / 30 terima / 40% loss** (burst 5 + ±5/dtk). Counter
> Tokyo3-Core: ACCEPT(limit)=96, **DROP=60** → paket hilang dibuang rule DROP.

---

## Soal 16 — Pencuri yang mencoba setiap pintu

**Diminta:** setiap koneksi TCP dari **Dummy-Plug** ke port **22, 23, 3306** di
Tokyo3-Core dicatat di log dengan prefix huruf besar `SCAN-NERV:` lalu **ditolak
seketika** (bukan menggantung). Port 80/8080 tetap bisa diakses; klien lain tak terganggu.

**File script:**

- `Soal_16/Tokyo3-Core/soal16.sh` → di **Tokyo3-Core**
  (per port 22/23/3306: `LOG --log-prefix "SCAN-NERV:"` lalu
  `REJECT --reject-with tcp-reset`, hanya match `-s 192.228.4.51` Dummy-Plug.
  **TIDAK flush INPUT** — rule Soal 15 tetap aman; idempoten `-C||-A`.)
- `Soal_16/Tokyo3-Core/counter16.sh` → di **Tokyo3-Core**: counter rule
  SCAN-NERV (+ dmesg/kern.log kalau terlihat — di container sering kosong).

**Verifikasi:** `Soal_16/uji/verify16.sh` → di **Dummy-Plug**: nc -w ke 22/23/3306
langsung ditolak (rc=1 & <2s), ke 80 (`Welcome to {hostname}`) dan 8080
(`syifa imutz`) tetap berhasil.

**Urutan menjalankan:**

1. `sh /root/soal16.sh` di **Tokyo3-Core**
2. `sh /root/counter16.sh` di **Tokyo3-Core** → catat baseline (0)
3. `sh /root/verify16.sh` di **Dummy-Plug** → 5 cek PASS
4. `sh /root/counter16.sh` di **Tokyo3-Core** → counter SCAN-NERV naik tiap ketukan

> Bukti log = **counter rule LOG** (pkts naik), karena kernel log sering tak
> terlihat di container.

> **Hasil uji (sudah dijalankan):** verify16 di Dummy-Plug → **5/5 PASS**
> (port 22/23/3306 DITOLAK SEKETIKA 0s; port 80 = `Welcome to Tokyo3-Core`,
> 8080 = `syifa imutz`). Counter SCAN-NERV naik **0 → 1 pkts per port**
> (LOG & REJECT keduanya mencatat ketukan Dummy-Plug).

---

## Soal 17 — Sihir hitam di jalur paket

**Diminta:** di **Fuyutsuki** (gateway Switch-Terminal), alihkan setiap koneksi
**TCP** dari **Magi-Casper** ke **Zeruel** supaya sampai di **Pen-Pen**. Casper
tidak boleh sadar — balasan yang diterimanya tetap terlihat datang dari Zeruel.
Ping TIDAK dialihkan. Listener TCP 9000 di Pen-Pen dan Zeruel. Bukti: pesan
dari Casper muncul di **Pen-Pen, bukan Zeruel** + tabel conntrack di Fuyutsuki.

**File script (masing-masing sekali jalan — install + fix + verifikasi otomatis):**

- `Soal_17/Fuyutsuki/soal17.sh` → di **Fuyutsuki**
  (otomatis: perbaiki `resolv.conf` kosong → pasang DNAT
  `nat PREROUTING: -s .58 -d .82 -p tcp -j DNAT --to-destination .194`
  (hanya `-p tcp` → ping tak dialihkan; conntrack menulis-ulang sumber balasan
  jadi Zeruel) → siapkan pembaca conntrack (tool, fallback `/proc`) → tulis
  `/root/conntrack17.sh` → cek jalur ke Pen-Pen. Idempoten `-C||-A`.)
- `Soal_17/{Pen-Pen,Zeruel}/listener17.sh` → file sama di **Pen-Pen & Zeruel**
  (install nc otomatis, bersihkan log lama, listener TCP 9000 + self-check
  LISTEN + log `/root/terima-9000.log`).
- `Soal_17/Casper/kirim17.sh` → di **Magi-Casper** (kirim ke `192.228.4.82:9000`
    - bukti ping tak dialihkan + petunjuk cek, semua tercetak otomatis).
- `Soal_17/Fuyutsuki/conntrack17.sh` → di **Fuyutsuki SETELAH kirim** (segera):
  entri conntrack (orig Casper→Zeruel, reply Pen-Pen→Casper) + counter DNAT.

**Urutan menjalankan:**

1. `sh /root/soal17.sh` di **Fuyutsuki**
2. `sh /root/listener17.sh` di **Pen-Pen** dan di **Zeruel**
3. `sh /root/kirim17.sh` di **Magi-Casper** → screenshot console/log:
   **Pen-Pen ada pesan, Zeruel kosong**
4. `sh /root/conntrack17.sh` di **Fuyutsuki** (SEGERA — entri berumur pendek)
   → screenshot entri conntrack + counter DNAT naik

> Bukti ping tak dialihkan dicetak otomatis oleh `kirim17.sh` (`ping -c2 192.228.4.82`).

---

## Soal 18 — Gerbang Monolith dan Radar

**Diminta:** aturan di **Shigeru**. Zona sensitif = Monolith + Radar. Node
**dalam** zona boleh memulai koneksi ke mana saja (balasan tetap sampai);
node **luar** tidak boleh memulai koneksi ke dalam zona; pengecualian:
**ping dari subnet Terminal** boleh masuk. Penolakan berdasarkan **arah
datang** (sisi Shigeru yang menghadap Gendo), **bukan** menulis subnet luar
satu per satu (subnet baru otomatis terblokir).

**File script:**

- `Soal_18/Shigeru/soal18.sh` → di **Shigeru**
  (FORWARD dibangun ulang: `ESTABLISHED,RELATED ACCEPT` →
  `-i eth0 -s 192.228.4.56/29 -p icmp ACCEPT` (pengecualian Terminal) →
  `-i eth0 -d 192.228.4.80/29 REJECT` + `-i eth0 -d 192.228.4.88/29 REJECT`.
  Blok berdasarkan **interface eth0** (arah dari Gendo) + tujuan zona,
  bukan daftar subnet sumber. Self-check urutan rule.)
- `Soal_18/uji/verify18.sh` → copy ke **Magi-Casper** (ping Zeruel BERHASIL),
  **Lilith** (ping Zeruel GAGAL), **Zeruel** (ping Lilith BERHASIL — bonus
  bukti zona keluar bebas).

**Urutan menjalankan:**

1. `sh /root/soal18.sh` di **Shigeru** → FORWARD terpasang + self-check
2. `sh /root/verify18.sh` di **Magi-Casper** → ping Zeruel BERHASIL
3. `sh /root/verify18.sh` di **Lilith** → ping Zeruel DITOLAK
4. `sh /root/verify18.sh` di **Zeruel** → ping Lilith BERHASIL

> **Interaksi Soal 17:** tidak konflik — DNAT di Fuyutsuki (node lain) tak
> tersentuh; TCP Casper→Zeruel dialihkan sebelum menyentuh Shigeru; ping
> Casper→Zeruel tetap jalan lewat pengecualian Terminal (justru bukti soal 18).

---

## Soal 19 — Hukuman untuk sang pengkhianat

**Diminta:** **Armisael** (.83) tidak boleh bicara dengan siapa pun — semua
lalu lintas masuk & keluar, termasuk ke gateway dan tetangga satu switch.
**Zeruel** (.82) tidak boleh ikut terhukum. Isolasi **TIDAK dikerjakan di
dalam Armisael** (pengkhianat tak bisa dipercaya) → aturan utama di **Shigeru**.
Uji nc: listener TCP 9000 di Armisael, Zeruel, Lilith; Seele via TCP 53.

**File script (masing-masing sekali jalan):**
- `Soal_19/Shigeru/soal19.sh` → di **Shigeru**: dua rule disisipkan di
  **puncak FORWARD** (di atas ESTABLISHED & gerbang Soal 18, agar koneksi
  lama ikut putus): `-s .83 REJECT` + `-d .83 REJECT`. Match **host tunggal**
  → Zeruel tak tersentuh. Self-check posisi rule.
- `Soal_19/Armisael/armisael19.sh` → di **Armisael**: melengkapi jalur yang
  **tidak lewat router** (L2 langsung ke gateway .81 & Zeruel .82 satu
  switch — router tak bisa memfilternya): INPUT/OUTPUT REJECT, ESTABLISHED
  dipertahankan agar sesi shell tidak putus + self-test ping otomatis.
- `Soal_19/uji/verify19-zeruel.sh` → di **Zeruel**: ping Seele ✓, Lilith ✓,
  Armisael ✗ (ditolak).
- `Soal_19/uji/verify19-lilith.sh` → di **Lilith**: ping Armisael ✗, Zeruel ✓.

**Urutan menjalankan:**
1. `sh /root/soal19.sh` di **Shigeru**
2. `sh /root/armisael19.sh` di **Armisael** (self-test: ping Seele/Zeruel/gateway gagal)
3. `sh /root/verify19-zeruel.sh` di **Zeruel** → 3/3 PASS (Zeruel normal)
4. `sh /root/verify19-lilith.sh` di **Lilith** → 2/2 PASS
5. Uji nc: listener 9000 di Armisael-Zeruel-Lilith (polanya = `listener17.sh`);
   dari **Armisael** nc ke Seele:53 / Zeruel / Lilith → gagal;
   dari **Zeruel** nc ke Seele:53 / Lilith → berhasil.

> Nyalakan listener 9000 di ketiga node SEBELUM `armisael19.sh`
> (setelah itu listener di Armisael tak lagi dapat koneksi baru — justru bukti).

---

# BABAK FINAL — Siap Dihancurkan, Siap Dibangun Lagi

## Soal 20 — Uji kebakaran Geofront

**Diminta:** pilih **tiga node** sendiri, minimal satu router. Di tiap node:
simpan rule (`iptables-save` → `/root/<nama>.rules`), hapus semua rule iptables
**termasuk tabel nat** + hapus rute yang ditambahkan sendiri, pulihkan rule
(`iptables-restore`) dan rute (`/root/<nama>.sh`). Lakukan **dua kali
berturut-turut**. Hasil sama: rule & rute tidak dobel, node berfungsi semula.
Bukti: jumlah baris `iptables -S` & `iptables -t nat -S` sama setelah pemulihan
pertama & kedua + node berfungsi lagi.

**Pilihan 3 node:** **Gendo** (router: rute + NAT + firewall), **Magi-Casper**
(hardening 11+12), **Tokyo3-Core** (limit 15 + scan 16) — paling berharga kalau pulih gagal.

**File script:**
- `Soal_20/Gendo/soal20.sh` → di **Gendo** *(v2: pulih rute via
  `/root/gendo-rute.sh` — SELALU dibuat ulang, 22 rute statis soal 2.
  Jangan memakai `/root/gendo.sh` — itu milik soal 4-5 (NAT+firewall), bukan
  pulih rute; pakai dia = rute tidak pernah pulih).
  Backup `iptables-save` → `/root/gendo.rules` + `ip route save` → `/root/gendo.routes`;
  hancur (flush filter+nat+mangle+raw, policy ACCEPT, hapus rute statis kita);
  pulih (`iptables-restore` + `bash /root/gendo-rute.sh`); cek fungsi
  (ping Yui + rute ringkas). **Dua siklus** + tabel perbandingan
  `filter=/nat=` awal vs pulih-1 vs pulih-2 → `[PASS] SAMA`.
- `Soal_20/Magi-Casper/soal20.sh` → di **Magi-Casper** (pola sama; cek fungsi:
  policy DROP + anti-ping + izin 5000; bukti baris 2 siklus).
- `Soal_20/Tokyo3-Core/soal20.sh` → di **Tokyo3-Core** (pola sama; cek fungsi:
  limit + SCAN-NERV + DROP; bukti baris 2 siklus).
- `Soal_20/uji/verify20-tokyo3.sh` → di **Lilith** (port 80/8080 + ping, setelah pemulihan)
- `Soal_20/uji/verify20-casper.sh` → di **Unit-00** (ping Casper tetap ditolak + nc 5000 berhasil)
- `Soal_20/uji/cek20.sh` → di **Gendo, Magi-Casper, Tokyo3-Core** (file sama,
  kenali hostname sendiri): bukti lengkap satu running — jumlah baris
  `iptables -S`/`-t nat -S`, file backup `/root/<nama>.rules`, dan fungsi
  per node (Gendo: rute ringkas+Dogma+MASQUERADE+policy FORWARD DROP;
  Casper: policy DROP+anti-ping+izin 5000+ESTABLISHED; Core: limit+SCAN-NERV+DROP).

**Urutan menjalankan:**
1. `bash /root/gendo.sh` di **Gendo** (pra-syarat: NAT+firewall soal 4-5 penuh lagi)
2. `bash /root/soal20.sh` di **Gendo** → 2 siklus + tabel perbandingan baris
3. `bash /root/soal20.sh` di **Magi-Casper** → 2 siklus + tabel perbandingan baris
4. `bash /root/soal20.sh` di **Tokyo3-Core** → 2 siklus + tabel perbandingan baris
5. `bash /root/verify20-tokyo3.sh` di **Lilith** → layanan Core hidup lagi
6. `bash /root/verify20-casper.sh` di **Unit-00** → Casper berfungsi semula
7. `bash /root/cek20.sh` di **Gendo, Magi-Casper, Tokyo3-Core** → bukti akhir per node

> ⚠️ **Jebakan yang sudah terjadi & dijaga:** `/root/gendo.sh` milik soal 4-5
> (NAT+firewall), BUKAN pulih rute — soal20 v1 memakainya sehingga rute Gendo
> tidak pernah pulih (Lilith/Unit-00 FAIL semua). v2 memakai
> `/root/gendo-rute.sh` (SELALU dibuat ulang, 22 rute soal 2) + pengaman
> backup-kosong (jangan menimpa backup baik dgn backup kosong).
> Urutan penting: soal 20 dieksekusi **paling akhir** (setelah 19), karena
> script-nya menghapus & memulihkan rule soal-soal sebelumnya.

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
