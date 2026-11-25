#!/bin/sh
# ============================================================================
# verify11.sh — Verifikasi Soal 11 dari sisi CASPER (ping keluar harus jalan).
# DIJALANKAN DI : node **Magi-Casper**
# ============================================================================
PASS=0; FAIL=0
echo "==> Verifikasi Soal 11 dari Magi-Casper (ping keluar)"

if ping -c 2 -W 2 192.228.4.59 >/dev/null 2>&1; then
  echo "[PASS] Casper -> ping Balthasar (192.228.4.59)"; PASS=$((PASS+1))
else
  echo "[FAIL] Casper -> ping Balthasar"; FAIL=$((FAIL+1))
fi

if ping -c 2 -W 2 192.228.4.74 >/dev/null 2>&1; then
  echo "[PASS] Casper -> ping Lilith (192.228.4.74)"; PASS=$((PASS+1))
else
  echo "[FAIL] Casper -> ping Lilith"; FAIL=$((FAIL+1))
fi

if [ "$FAIL" = "0" ]; then echo "=> Soal 11 (sisi Casper): SEMUA PASS (${PASS} cek)"; else echo "=> Soal 11 (sisi Casper): ADA ${FAIL} FAIL"; fi
