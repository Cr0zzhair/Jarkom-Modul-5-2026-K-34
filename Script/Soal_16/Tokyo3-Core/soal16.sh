#!/bin/bash
# ============================================================================
# soal16.sh — SOAL 16: Pencuri yang mencoba setiap pintu (log + REJECT scan).
#
# DIJALANKAN DI : node **Tokyo3-Core** (192.228.4.106, Switch-Cmd)
# CARA PAKAI    : paste blok cat > ... << 'EOF' di terminal -> jalan sendiri
#
# ATURAN:
#   - Setiap koneksi TCP dari **Dummy-Plug** (192.228.4.51, Switch-Lab) ke
#     port **22, 23, 3306** di Tokyo3-Core:
#       1) dicatat di log kernel dengan prefix huruf besar "SCAN-NERV:"
#       2) langsung DITOLAK (REJECT tcp-reset -> klien langsung "refused",
#          bukan menggantung)
#   - Port 80 dan 8080 tetap bisa diakses; klien lain tidak terganggu
#     (rule hanya mencocokkan sumber Dummy-Plug).
#
# CATATAN: script TIDAK flush INPUT — rule Soal 15 (rate-limit ping) tetap aman.
# Idempoten: rule hanya ditambah sekali, aman dijalankan ulang.
# BUKTI LOG: kernel log sering tak terlihat di container -> bukti utama =
# counter rule LOG (sh /root/counter16.sh di Tokyo3-Core).
# ============================================================================

DP=192.228.4.51          # Dummy-Plug (Switch-Lab)
PORTS="22 23 3306"       # port sensitif yang diketuk pencuri

echo "==> [Tokyo3-Core] Firewall SEBELUM (diagnosis):"
iptables -S INPUT

for p in $PORTS; do
  # --- rule pencatat: setiap percobaan koneksi -> LOG prefix SCAN-NERV: ---
  if iptables -C INPUT -s "$DP" -p tcp --dport "$p" \
       -j LOG --log-prefix "SCAN-NERV:" --log-level 4 2>/dev/null \
     || iptables -A INPUT -s "$DP" -p tcp --dport "$p" \
       -j LOG --log-prefix "SCAN-NERV:" --log-level 4 2>/dev/null; then
    : # ok
  else
    echo "[PERINGATAN] rule LOG untuk port $p gagal ditambahkan (modul xt_LOG?)"
  fi
  # --- rule pembanting: tolak seketika ---
  iptables -C INPUT -s "$DP" -p tcp --dport "$p" \
       -j REJECT --reject-with tcp-reset 2>/dev/null \
    || iptables -A INPUT -s "$DP" -p tcp --dport "$p" \
       -j REJECT --reject-with tcp-reset \
    || { echo "[GAGAL] rule REJECT port $p tidak terpasang"; exit 1; }
done

echo "==> [Tokyo3-Core] Rule SCAN (port 22/23/3306 dari Dummy-Plug):"
iptables -S INPUT | grep -E "SCAN-NERV|--dport (22|23|3306)"

echo "==> [Tokyo3-Core] Counter rule SCAN (semua harus 0 dulu):"
iptables -L INPUT -v -n | grep -E "SCAN-NERV|--dport (22|23|3306)"

echo "==> [Tokyo3-Core] Selesai:"
echo "    - Dummy-Plug mengetuk 22/23/3306 -> tercatat + langsung ditolak"
echo "    - port 80/8080 + klien lain: tidak tersentuh"
echo "==> Bukti: sh /root/verify16.sh  (di Dummy-Plug) + sh /root/counter16.sh (di sini)"
