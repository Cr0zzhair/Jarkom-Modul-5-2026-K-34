#!/bin/sh
# ============================================================================
# verify12.sh — Verifikasi Soal 12 dari sisi UNIT-00 (nc ke Casper:5000).
# DIJALANKAN DI : node **Unit-00**
# ============================================================================
echo "==> Verifikasi Soal 12 dari Unit-00"

# pastikan ada nc
if ! command -v nc >/dev/null 2>&1; then
  echo "==> Install netcat-traditional di Unit-00..."
  apt-get update -qq >/dev/null 2>&1
  apt-get install -y -qq netcat-traditional >/dev/null 2>&1
fi

if echo "tes dari Unit-00 ke Casper" | nc -w 3 192.228.4.58 5000 >/dev/null 2>&1; then
  echo "[PASS] nc Unit-00 -> Casper:5000 BERHASIL"
else
  echo "[FAIL] nc Unit-00 -> Casper:5000 gagal (jalankan Magi-Casper/soal12.sh dulu)"
fi
