# Fase 1 (Soal 1–5) — Operation Geofront

Dokumentasi script & bukti, disusun **per soal** (lengkap: yang diminta + file script + di mana verify + output).

---

## Struktur Folder

```
Script/
├── router.sh               ← Soal 2 & 3 (copy ke SEMUA 17 router)
├── gendo.sh                ← Soal 4 & 5 (copy ke GENDO saja)
├── node-uji/
│   ├── armisael-tmp.sh     ← IP sementara (Soal 3–5)
│   ├── lilith-tmp.sh
│   ├── sachiel-tmp.sh
│   └── commnet-tmp.sh
├── verify/                 ← script verifikasi per soal (PASS/FAIL)
│   ├── verify2.sh
│   ├── verify3.sh
│   ├── verify4.sh
│   └── verify5.sh
├── pohon-ip.txt            ← Soal 1 (pohon IP ASCII)
└── prompt-penggambar.md    ← Soal 1 (perintah untuk agent gambar)
```

Semua script **idempoten** (aman dijalankan ulang, tidak dobel IP/route/rule).

---

## Soal 1 — VLSM

**Diminta:** bagi prefix kelompok dengan VLSM untuk 17 LAN + 16 link, urut dari kebutuhan terbesar. Tabel berisi network, prefix, gateway, broadcast, IP terpakai, sisa. Gambar pohon IP dengan subnet jalur **Dummy-Plug → Armisael** dilingkari. Jelaskan hitungan satu subnet di laporan.

**File script:** tidak ada (murni perhitungan).

**Output:**
- `VLSM-Modul-5.xlsx` (tabel lengkap 33 subnet).
- `pohon-ip.txt` (pohon IP teks).
- `prompt-penggambar.md` (perintah untuk menggambar pohon IP).

---

## Soal 2 — Setup GNS3, IP router, IP forwarding

**Diminta:** pasang semua node sesuai topologi, beri IP tiap interface router sesuai Soal 1, aktifkan IP forwarding semua router. Hanya Gendo yang ke NAT1 via DHCP.

**File script:**
- `router.sh` → copy & jalankan di **semua 17 router** (`sh /root/router.sh`).

**Verifikasi:**
- `verify2.sh` → jalankan di **semua 17 router** (`sh verify2.sh`).
  Cek: `ip_forward=1` + ping semua tetangga link.

**Output yang diharapkan:**
- `ip -br` tiap router (tercetak otomatis di akhir `router.sh`).
- `ping` dua ujung tiap link router–router (tercakup oleh `verify2.sh`).

---

## Soal 3 — Routing statis + summarization

**Diminta:** hubungkan semua subnet, rute sesedikit mungkin. Non-Gendo: default route ke atas + rute subnet di bawahnya. Gendo: default ke NAT1 (otomatis dari DHCP). Ringkas subnet cabang yang bisa jadi 1 CIDR. IP sementara node uji.

**File script:**
- `router.sh` → routing statis (sudah dari Soal 2, bagian `add_route`).
- `node-uji/armisael-tmp.sh` → jalankan di **Armisael**.
- `node-uji/lilith-tmp.sh` → jalankan di **Lilith**.
- `node-uji/sachiel-tmp.sh` → jalankan di **Sachiel**.
- `node-uji/commnet-tmp.sh` → jalankan di **Comm-Net**.

**Summarization yang dipakai (di Gendo):**
| Rute ringkas | Mencakup |
|---|---|
| `192.228.4.112/29` | link Yui–Shinji + Yui–Rei |
| `192.228.4.136/29` | link Asuka–Kensuke + Asuka–Ritsuko |
| `192.228.4.80/28` | Monolith + Radar (cabang Shigeru) |

**Verifikasi:**
- `verify3.sh` → jalankan di **Armisael** (`sh verify3.sh`).
  Cek: ping Lilith, Sachiel, Comm-Net.

**Output yang diharapkan:** Armisael bisa ping **Lilith, Sachiel, Comm-Net**.

> Urutan: `router.sh` (17 router) → 4× `node-uji/*.sh` → `verify3.sh` di Armisael.

---

## Soal 4 — NAT (Gendo)

**Diminta:** seluruh jaringan akses internet lewat Gendo. Tidak boleh perlu diubah saat IP NAT1 berganti. Hanya traffic prefix internal yang di-NAT; antar-LAN tetap alamat asli. DNS resolve jalan.

**File script:**
- `gendo.sh` → jalankan di **Gendo** (bagian NAT + sudah termasuk IP/route bila belum).
- `node-uji/*.sh` → sudah menyetel `nameserver 8.8.8.8` (dari Soal 3).

**Verifikasi:**
- `verify4.sh` → jalankan di **Armisael** dan **Lilith** (`sh verify4.sh`).
  Cek: ping `8.8.8.8` + ping `deb.debian.org`.
- Counter NAT (manual) di **Gendo**: `iptables -t nat -L POSTROUTING -v -n`.

**Output yang diharapkan:**
- `ping 8.8.8.8` dan `ping deb.debian.org` dari Armisael & Lilith **berhasil**.
- Counter rule NAT naik.

---

## Soal 5 — Firewall (Gendo)

**Diminta:** policy INPUT & FORWARD → DROP. Izinkan: (a) established/related, (b) internal→internet, (c) antar-LAN, (d) internal→Gendo. Loopback & DHCP NAT1 tetap jalan. Koneksi baru dari NAT1 ditolak. Soal 2–4 tetap jalan.

**File script:**
- `gendo.sh` → jalankan di **Gendo** (bagian firewall).

**Verifikasi:**
- `verify5.sh` → jalankan di **Gendo** (`sh verify5.sh`).
  Cek: policy INPUT/FORWARD = DROP + rule MASQUERADE + tampilkan rule.
- Ping dari Armisael → jalankan `verify4.sh` di **Armisael** (harus masih PASS).

**Output yang diharapkan:**
- `iptables -S` di Gendo.
- `ping 8.8.8.8` dari Armisael **masih berhasil**.

---

## Catatan Teknis

- **Prefix internal:** `192.228.0.0/21` (variabel `INTERNAL` di `gendo.sh`, gampang diubah).
- **Mapping interface** sudah sesuai data GNS3 (lihat `router.sh`, tiap router `ethX` sudah benar).
- **Node uji** pakai IP sesuai VLSM: Armisael `.83`, Lilith `.74`, Sachiel `.130`, Comm-Net `.2`.
- **Hostname:** `router.sh` & `verify2.sh` membaca `$(hostname)`. Kalau GNS3 tidak set hostname = nama node, jalankan `sh router.sh <nama>` / `sh verify2.sh <nama>`.
