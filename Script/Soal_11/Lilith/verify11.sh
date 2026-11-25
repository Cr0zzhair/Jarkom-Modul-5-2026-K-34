#!/bin/sh
# ============================================================================
# verify11.sh — Verifikasi Soal 11 dari LILITH (ping ke Casper harus DITOLAK).
# DIJALANKAN DI : node **Lilith**
# ============================================================================
echo "==> Verifikasi Soal 11 dari Lilith"

if ping -c 2 -W 2 192.228.4.58 >/dev/null 2>&1; then
  echo "[FAIL] ping ke Casper BERHASIL — seharusnya DITOLAK (jalankan Magi-Casper/soal11.sh)"
else
  echo "[PASS] ping ke Casper (192.228.4.58) DITOLAK — sesuai Soal 11"
fi
