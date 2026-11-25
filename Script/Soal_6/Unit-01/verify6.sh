#!/bin/sh
# ============================================================================
# verify6.sh — Verifikasi Soal 6 (IP statis permanen node non-router)
# Jalankan di Unit-01:  sh verify6.sh
# Bukti soal: ip -br + ping ke gateway dari Unit-01.
# ============================================================================

PASS=0; FAIL=0
echo "==> Verifikasi Soal 6 dari Unit-01"

echo "--- ip -br addr ---"
ip -br addr
echo "--------------------"

if ping -c 1 -W 2 192.228.4.65 >/dev/null 2>&1; then
  echo "[PASS] ping gateway (192.228.4.65)"; PASS=$((PASS+1))
else
  echo "[FAIL] ping gateway (192.228.4.65)"; FAIL=$((FAIL+1))
fi

if ip -4 addr show dev eth0 2>/dev/null | grep -q "192.228.4.66"; then
  echo "[PASS] IP Unit-01 = 192.228.4.66/29"; PASS=$((PASS+1))
else
  echo "[FAIL] IP Unit-01 belum 192.228.4.66 (jalankan node.sh)"; FAIL=$((FAIL+1))
fi

if [ -f /etc/network/interfaces ] && grep -q "192.228.4.66" /etc/network/interfaces 2>/dev/null; then
  echo "[PASS] IP tersimpan permanen (/etc/network/interfaces)"; PASS=$((PASS+1))
else
  echo "[FAIL] IP belum tersimpan permanen"; FAIL=$((FAIL+1))
fi

if [ "$FAIL" = "0" ]; then echo "=> Soal 6: SEMUA PASS (${PASS} cek)"; else echo "=> Soal 6: ADA ${FAIL} FAIL (${PASS} pass)"; fi
