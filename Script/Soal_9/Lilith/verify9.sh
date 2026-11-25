#!/bin/sh
# ============================================================================
# verify9.sh — Verifikasi Soal 9 (Lilith bisa ping Armisael lagi).
# DIJALANKAN DI : node **Lilith**
# ============================================================================
PASS=0; FAIL=0
echo "==> Verifikasi Soal 9 dari Lilith"

if ping -c 2 -W 2 192.228.4.83 >/dev/null 2>&1; then
  echo "[PASS] ping Armisael (192.228.4.83)"; PASS=$((PASS+1))
else
  echo "[FAIL] ping Armisael (192.228.4.83) — jalankan Shigeru/soal9.sh dulu"; FAIL=$((FAIL+1))
fi

if [ "$FAIL" = "0" ]; then echo "=> Soal 9: SEMUA PASS (${PASS} cek)"; else echo "=> Soal 9: ADA ${FAIL} FAIL"; fi
