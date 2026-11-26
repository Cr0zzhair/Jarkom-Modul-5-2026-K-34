#!/bin/sh
# ============================================================================
# verify20-casper.sh — Uji fungsi Magi-Casper SETELAH pemulihan (soal 20).
# Jalankan di **Unit-00** (192.228.4.68):  sh verify20-casper.sh
#   - ping Casper tetap DITOLAK (hardening soal 11 pulih)
#   - nc TCP 5000 Casper BERHASIL (izin soal 12 pulih)
# ============================================================================

CA=192.228.4.58
PASS=0; FAIL=0
echo "==> Uji fungsi Magi-Casper setelah pemulihan (dari Unit-00)"

if ! command -v nc >/dev/null 2>&1; then
  apt-get update -y >/dev/null 2>&1; apt-get install -y netcat-traditional >/dev/null 2>&1
fi

if ping -c2 -W2 "$CA" >/dev/null 2>&1; then
  echo "[FAIL] ping ke Casper malah berhasil (anti-ping hilang!)"; FAIL=$((FAIL+1))
else
  echo "[PASS] ping ke Casper tetap ditolak (hardening pulih)"; PASS=$((PASS+1))
fi

if printf 'tes-20\n' | nc -w 3 "$CA" 5000 >/dev/null 2>&1; then
  echo "[PASS] nc TCP 5000 berhasil (izin pulih)"; PASS=$((PASS+1))
else
  echo "[FAIL] nc TCP 5000 gagal"; FAIL=$((FAIL+1))
fi

if [ "$FAIL" = "0" ]; then echo "=> Casper berfungsi semula: PASS ($PASS cek)"; else echo "=> ADA $FAIL FAIL"; fi
