#!/bin/sh
# ============================================================================
# verify12.sh — Verifikasi Soal 12 di sisi CASPER.
# DIJALANKAN DI : node **Magi-Casper**
# Cek: policy INPUT DROP tetap + ping masuk tetap ditolak + balasan koneksi
#      jalan (apt-get update berhasil).
# ============================================================================
PASS=0; FAIL=0
echo "==> Verifikasi Soal 12 di Magi-Casper"

if iptables -S 2>/dev/null | grep -q -- "-P INPUT DROP"; then
  echo "[PASS] policy INPUT tetap DROP (hardening tidak dibatalkan)"; PASS=$((PASS+1))
else
  echo "[FAIL] policy INPUT bukan DROP"; FAIL=$((FAIL+1))
fi

if iptables -S 2>/dev/null | grep -qE -- "icmp-type (8|echo-request)"; then
  echo "[PASS] ping masuk tetap ditolak (Soal 11 dipertahankan)"; PASS=$((PASS+1))
else
  echo "[FAIL] rule anti-ping hilang"; FAIL=$((FAIL+1))
fi

if iptables -S 2>/dev/null | grep -q "ESTABLISHED"; then
  echo "[PASS] rule ESTABLISHED,RELATED ada (balasan koneksi jalan)"; PASS=$((PASS+1))
else
  echo "[FAIL] rule ESTABLISHED,RELATED hilang (jalankan soal12.sh)"; FAIL=$((FAIL+1))
fi

echo "==> apt-get update di Casper (butuh beberapa detik)..."
if apt-get update >/dev/null 2>&1; then
  echo "[PASS] apt-get update BERHASIL"; PASS=$((PASS+1))
else
  echo "[FAIL] apt-get update gagal"; FAIL=$((FAIL+1))
fi

if [ "$FAIL" = "0" ]; then echo "=> Soal 12 (sisi Casper): SEMUA PASS (${PASS} cek)"; else echo "=> Soal 12 (sisi Casper): ADA ${FAIL} FAIL (${PASS} pass)"; fi
