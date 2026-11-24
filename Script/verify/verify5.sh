#!/bin/bash
# ============================================================================
# verify5.sh — Verifikasi Soal 5 (firewall Gendo)
#
# Jalankan di node Gendo:
#       sh verify5.sh
# Cek: policy INPUT & FORWARD DROP + tampilkan rule + counter NAT.
# (Bukti ping 8.8.8.8 dari Armisael: jalankan verify4.sh di Armisael)
# ============================================================================

PASS=0; FAIL=0
echo "==> Verifikasi Soal 5 (firewall) di Gendo"

# policy INPUT
if iptables -S 2>/dev/null | grep -q -- "-P INPUT DROP"; then
  echo "[PASS] policy INPUT = DROP"; PASS=$((PASS+1))
else
  echo "[FAIL] policy INPUT bukan DROP"; FAIL=$((FAIL+1))
fi

# policy FORWARD
if iptables -S 2>/dev/null | grep -q -- "-P FORWARD DROP"; then
  echo "[PASS] policy FORWARD = DROP"; PASS=$((PASS+1))
else
  echo "[FAIL] policy FORWARD bukan DROP"; FAIL=$((FAIL+1))
fi

# ada rule MASQUERADE (Soal 4)
if iptables -t nat -S 2>/dev/null | grep -q "MASQUERADE"; then
  echo "[PASS] rule NAT MASQUERADE ada"; PASS=$((PASS+1))
else
  echo "[FAIL] rule NAT MASQUERADE tidak ada"; FAIL=$((FAIL+1))
fi

echo ""
echo "--- iptables -S ---"
iptables -S 2>/dev/null
echo "--- iptables -t nat -S ---"
iptables -t nat -S 2>/dev/null
echo "--- counter NAT (POSTROUTING) ---"
iptables -t nat -L POSTROUTING -v -n 2>/dev/null

echo ""
echo "Catatan: bukti 'ping 8.8.8.8 dari Armisael' -> jalankan verify4.sh di Armisael."
if [ "$FAIL" = "0" ]; then echo "=> Soal 5: SEMUA PASS (${PASS} cek)"; else echo "=> Soal 5: ADA ${FAIL} FAIL (${PASS} pass)"; fi
