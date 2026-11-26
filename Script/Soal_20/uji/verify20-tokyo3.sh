#!/bin/sh
# ============================================================================
# verify20-tokyo3.sh — Uji fungsi Tokyo3-Core SETELAH pemulihan (soal 20).
# Jalankan di **Lilith**:  sh verify20-tokyo3.sh
#   - port 80  -> "Welcome to Tokyo3-Core"
#   - port 8080 -> "syifa imutz"
#   - ping biasa -> berhasil (limit tak menyentuh ping normal)
# ============================================================================

PP=192.228.4.106
PASS=0; FAIL=0
echo "==> Uji fungsi Tokyo3-Core setelah pemulihan (dari Lilith)"

if ! command -v nc >/dev/null 2>&1; then
  apt-get update -y >/dev/null 2>&1; apt-get install -y netcat-traditional >/dev/null 2>&1
fi

out=$(printf 'tes\n' | nc -w 3 "$PP" 80 2>/dev/null)
printf '%s' "$out" | grep -qi "Welcome" && { echo "[PASS] port 80 -> \"$out\""; PASS=$((PASS+1)); } || { echo "[FAIL] port 80 (out=\"$out\")"; FAIL=$((FAIL+1)); }

out=$(printf 'tes\n' | nc -w 3 "$PP" 8080 2>/dev/null)
printf '%s' "$out" | grep -qi "imutz" && { echo "[PASS] port 8080 -> \"$out\""; PASS=$((PASS+1)); } || { echo "[FAIL] port 8080 (out=\"$out\")"; FAIL=$((FAIL+1)); }

if ping -c1 -W2 "$PP" >/dev/null 2>&1; then echo "[PASS] ping biasa berhasil"; PASS=$((PASS+1)); else echo "[FAIL] ping biasa gagal"; FAIL=$((FAIL+1)); fi

if [ "$FAIL" = "0" ]; then echo "=> Tokyo3-Core berfungsi semula: PASS ($PASS cek)"; else echo "=> ADA $FAIL FAIL"; fi
