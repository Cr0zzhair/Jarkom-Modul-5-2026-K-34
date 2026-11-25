#!/bin/sh
# ============================================================================
# verify11.sh — Verifikasi Soal 11 dari MAGI-BALTHASAR (ping ke Casper harus
#               DITOLAK — termasuk tetangga satu switch).
# DIJALANKAN DI : node **Magi-Balthasar**
# ============================================================================
echo "==> Verifikasi Soal 11 dari Magi-Balthasar"

if ping -c 2 -W 2 192.228.4.58 >/dev/null 2>&1; then
  echo "[FAIL] ping ke Casper BERHASIL — seharusnya DITOLAK (jalankan Magi-Casper/soal11.sh)"
else
  echo "[PASS] ping ke Casper (192.228.4.58) DITOLAK — sesuai Soal 11"
fi
