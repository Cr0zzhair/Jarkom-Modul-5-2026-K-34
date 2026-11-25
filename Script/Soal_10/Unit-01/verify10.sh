#!/bin/sh
# ============================================================================
# verify10.sh — Verifikasi Soal 10 (Cage bisa internet lagi).
# DIJALANKAN DI : node **Unit-01**
# ============================================================================
PASS=0; FAIL=0
echo "==> Verifikasi Soal 10 dari Unit-01 (Cage)"

if ping -c 2 -W 2 8.8.8.8 >/dev/null 2>&1; then
  echo "[PASS] ping 8.8.8.8 (internet Cage sembuh)"; PASS=$((PASS+1))
else
  echo "[FAIL] ping 8.8.8.8 — jalankan Misato/soal10.sh + Gendo/soal10.sh dulu"; FAIL=$((FAIL+1))
fi

if ping -c 2 -W 2 192.228.4.74 >/dev/null 2>&1; then
  echo "[PASS] ping Lilith (antar-LAN tetap normal)"; PASS=$((PASS+1))
else
  echo "[FAIL] ping Lilith (antar-LAN seharusnya tidak terdampak)"; FAIL=$((FAIL+1))
fi

echo "Catatan laporan: alamat sumber Cage diterjemahkan di GENDO (MASQUERADE -o eth0)."
if [ "$FAIL" = "0" ]; then echo "=> Soal 10: SEMUA PASS (${PASS} cek)"; else echo "=> Soal 10: ADA ${FAIL} FAIL (${PASS} pass)"; fi
