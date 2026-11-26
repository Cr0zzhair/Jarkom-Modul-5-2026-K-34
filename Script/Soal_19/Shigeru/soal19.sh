#!/bin/bash
# ============================================================================
# soal19.sh — SOAL 19: Hukuman untuk sang pengkhianat (isolasi Armisael).
#
# DIJALANKAN DI : node **Shigeru** (gateway Monolith — BUKAN di dalam Armisael,
#                 "pengkhianat tidak bisa dipercaya")
# CARA PAKAI    : paste blok cat > ... << 'EOF' di terminal -> jalan sendiri
#
# ATURAN:
#   - Armisael (192.228.4.83) TIDAK boleh bicara dengan siapa pun:
#     SEMUA lalu lintas masuk & keluar diblokir — termasuk ke gateway
#     (Shigeru .81) dan tetangga satu switch (Zeruel .82) — ICIM/ICMP/TCP/UDP.
#   - Zeruel (.82, satu switch) TIDAK BOLEH ikut terhukum: rule hanya match
#     host .83 (bukan subnet), dan diuji eksplisit tetap normal.
#   - Isolasi di sisi router (Shigeru), bukan di dalam Armisael.
#
# IMPLEMENTASI:
#   [OUT] FORWARD -s .83  -> REJECT (pengkhianat tidak bisa mengirim keluar)
#   [IN ] FORWARD -d .83  -> REJECT (siapa pun tidak bisa memulai ke dia)
#   keduanya di ATAS semua rule lain FORWARD (termasuk gerbang Soal 18 dan
#   ESTABLISHED) — kalau di bawah ESTABLISHED, koneksi lama tetap lolos.
#   Kecuali trafik L2 langsung satu switch (gateway & Zeruel) yang tak pernah
#   menyentuh FORWARD router: jalur itu diblok di node Armisael sendiri via
#   armisael19.sh (perlengkapi, bukan inti isolasi; aturan utama tetap router).
# ============================================================================

ARMIS=192.228.4.83

fail() { echo "[GAGAL] $1"; exit 1; }

echo "==> [Shigeru] FORWARD SEBELUM (diagnosis):"
iptables -S FORWARD

# sisipkan rule isolasi di ATAS semua rule FORWARD lama (Soal 18 dst):
iptables -D FORWARD -s "$ARMIS" -j REJECT 2>/dev/null
iptables -D FORWARD -d "$ARMIS" -j REJECT 2>/dev/null
iptables -I FORWARD 1 -s "$ARMIS" -j REJECT \
  || fail "rule blokir keluar Armisael tidak terpasang"
iptables -I FORWARD 2 -d "$ARMIS" -j REJECT \
  || fail "rule blokir masuk Armisael tidak terpasang"

echo "==> [Shigeru] FORWARD SETELAH (dua rule teratas = isolasi Armisael):"
iptables -L FORWARD -v -n --line-numbers | head -8

echo "==> [Shigeru] Selesai:"
echo "    - Armisael .83: semua keluar+masuk lewat router = REJECT"
echo "    - Zeruel .82 tak tersentuh (rule match host tunggal, bukan subnet)"
echo "==> Bukti: sh /root/verify19-zeruel.sh (di Zeruel), verify19-lilith.sh (di Lilith),"
echo "    armisael19.sh di Armisael untuk blokir tetangga L2 satu switch."
