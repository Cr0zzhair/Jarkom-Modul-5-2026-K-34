#!/bin/bash
# ============================================================================
# soal18.sh — SOAL 18: Gerbang Monolith dan Radar (FORWARD di Shigeru).
#
# DIJALANKAN DI : node **Shigeru** (192.228.4.154/30 eth0 menghadap Gendo)
# CARA PAKAI    : paste blok cat > ... << 'EOF' di terminal -> jalan sendiri
#
# ATURAN:
#   - Zona sensitif = Switch-Monolith (192.228.4.80/29: Zeruel, Armisael)
#     dan Switch-Radar (192.228.4.88/29: Radar-Array).
#   - Node DI DALAM zona: boleh memulai koneksi ke mana saja; balasannya
#     tetap sampai (ESTABLISHED,RELATED paling atas).
#   - Node DI LUAR zona: tidak boleh MEMULAI koneksi ke dalam zona.
#   - Pengecualian: PING dari subnet Terminal (192.228.4.56/29 — Casper,
#     Balthasar, Melchior) boleh masuk.
#   - Penolakan berdasarkan ARAH DATANG: semua koneksi baru yang masuk lewat
#     sisi Shigeru yang menghadap Gendo (eth0) menuju zona -> REJECT.
#     TIDAK menulis subnet luar satu per satu -> subnet baru otomatis ikut
#     terblokir (satu interface, bukan daftar source).
#
# CATATAN: HANYA chain FORWARD di Shigeru yang dibangun ulang (kosong sebelum
# soal ini). INPUT Shigeru & router lain tidak disentuh. Idempoten.
# Interaksi soal 17: DNAT Casper->Zeruel di FUYUTSUKI (node lain) tidak
# tersentuh; ping Casper->Zeruel tetap jalan lewat pengecualian Terminal.
# ============================================================================

ZONA_MONOLITH=192.228.4.80/29   # Zeruel .82, Armisael .83
ZONA_RADAR=192.228.4.88/29      # Radar-Array .90
TERMINAL=192.228.4.56/29        # Casper .58, Balthasar .59, Melchior .60
WAN_IF=eth0                     # sisi Shigeru yang menghadap Gendo

fail() { echo "[GAGAL] $1"; exit 1; }

echo "==> [Shigeru] FORWARD SEBELUM (diagnosis):"
iptables -S FORWARD

# --- bangun ulang FORWARD dari nol (Shigeru belum punya rule lain) ---
iptables -F FORWARD
iptables -P FORWARD ACCEPT

# 1) balasan & koneksi terkait tetap lolos (zona boleh mulai koneksi ke mana saja)
iptables -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT \
  || fail "rule ESTABLISHED,RELATED tidak terpasang"

# 2) pengecualian: PING dari subnet Terminal boleh masuk ke zona
iptables -A FORWARD -i "$WAN_IF" -s "$TERMINAL" -p icmp -j ACCEPT \
  || fail "rule pengecualian Terminal tidak terpasang"

# 3) koneksi BARU dari sisi menghadap Gendo menuju zona -> REJECT
iptables -A FORWARD -i "$WAN_IF" -d "$ZONA_MONOLITH" -j REJECT \
  || fail "rule blokir Monolith tidak terpasang"
iptables -A FORWARD -i "$WAN_IF" -d "$ZONA_RADAR" -j REJECT \
  || fail "rule blokir Radar tidak terpasang"

# --- self-check: urutan wajib (exception sebelum REJECT) ---
POS_EST=$(iptables -S FORWARD | grep -n ESTABLISHED | cut -d: -f1)
POS_TER=$(iptables -S FORWARD | grep -n "Terminal\|4.56" | cut -d: -f1)
POS_MONO=$(iptables -S FORWARD | grep -n "4.80/29\|4.80/28" | cut -d: -f1)
[ -n "$POS_EST" ] && [ -n "$POS_TER" ] && [ -n "$POS_MONO" ] \
  && [ "$POS_TER" -lt "$POS_MONO" ] \
  || fail "self-check: urutan rule salah (pengecualian Terminal harus di atas blokir zona)"

echo "==> [Shigeru] FORWARD SETELAH + counter:"
iptables -L FORWARD -v -n

echo "==> [Shigeru] Selesai:"
echo "    - zona (Monolith+Radar) keluar: bebas, balasan sampai (ESTABLISHED)"
echo "    - luar -> zona: REJECT (kualat cepat), kecuali ping dari Terminal"
echo "    - subnet luar tidak ditulis satu per satu (blok berdasar arah eth0)"
echo "==> Bukti: sh /root/verify18.sh  (di Magi-Casper, Lilith, Zeruel)"
