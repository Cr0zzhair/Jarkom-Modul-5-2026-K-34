#!/bin/bash
# ============================================================================
# verify4.sh — Verifikasi Soal 4 (NAT + akses internet + DNS)
#
# Jalankan di node Armisael ATAU Lilith:
#       sh verify4.sh
# Bukti soal: ping 8.8.8.8 dan ping deb.debian.org berhasil.
# (Counter NAT dicek terpisah di Gendo: iptables -t nat -L POSTROUTING -v)
# ============================================================================

PASS=0; FAIL=0
echo "==> Verifikasi Soal 4 (NAT + internet) dari $(hostname)"

check_ping() {
  local name="$1" ip="$2"
  if ping -c 2 -W 2 "$ip" >/dev/null 2>&1; then
    echo "[PASS] ping $name ($ip)"; PASS=$((PASS+1))
  else
    echo "[FAIL] ping $name ($ip)"; FAIL=$((FAIL+1))
  fi
}

check_ping 8.8.8.8        8.8.8.8
check_ping deb.debian.org deb.debian.org

echo ""
echo "Catatan: cek counter rule NAT di Gendo dengan:"
echo "    iptables -t nat -L POSTROUTING -v -n"

if [ "$FAIL" = "0" ]; then echo "=> Soal 4: SEMUA PASS (${PASS} cek)"; else echo "=> Soal 4: ADA ${FAIL} FAIL (${PASS} pass)"; fi
