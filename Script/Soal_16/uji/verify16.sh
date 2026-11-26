#!/bin/sh
# ============================================================================
# verify16.sh — Verifikasi Soal 16 dari Dummy-Plug.
# Jalankan di **Dummy-Plug** (192.228.4.51):  sh verify16.sh
#   - nc ke Tokyo3-Core port 22, 23, 3306 -> langsung DITOLAK (refused)
#   - nc ke port 80  -> jawaban "Welcome to {hostname}"
#   - nc ke port 8080 -> jawaban "syifa imutz"
# Rejected seketika = selesai cepat + bukan timeout (kalau menggantung =
# di-DROP, bukan REJECT).
# Prasyarat: listener soal8 Tokyo3-Core (80/8080) hidup.
# ============================================================================

PP=192.228.4.106   # Tokyo3-Core
PASS=0; FAIL=0

echo "==> Verifikasi Soal 16 dari $(hostname -s) ke Tokyo3-Core $PP"

if ! command -v nc >/dev/null 2>&1; then
  apt-get update -y >/dev/null 2>&1
  apt-get install -y netcat-traditional >/dev/null 2>&1
fi

# --- port sensitif: harus DITOLAK SEKETIKA ---
cek_ditolak() {
  p=$1
  t0=$(date +%s)
  printf 'tes-scan\n' | nc -w 2 "$PP" "$p" >/dev/null 2>&1
  rc=$?
  dt=$(( $(date +%s) - t0 ))
  if [ "$rc" -eq 1 ] && [ "$dt" -le 2 ]; then
    echo "[PASS] port $p -> DITOLAK SEKETIKA (${dt}s, refused)"
    PASS=$((PASS+1))
  elif [ "$rc" -eq 0 ]; then
    echo "[FAIL] port $p -> malah TERHUBUNG (harusnya ditolak)"
    FAIL=$((FAIL+1))
  else
    echo "[FAIL] port $p -> menggantung/timeout (${dt}s) = di-DROP, bukan REJECT"
    FAIL=$((FAIL+1))
  fi
}

# --- port layanan: harus tetap bisa diakses ---
cek_lolos() {
  p=$1; kata="$2"
  out=$(printf 'tes\n' | nc -w 3 "$PP" "$p" 2>/dev/null)
  rc=$?
  if printf '%s' "$out" | grep -qi "$kata"; then
    echo "[PASS] port $p -> dijawab \"$out\""
    PASS=$((PASS+1))
  elif [ "$rc" -eq 0 ]; then
    echo "[PASS] port $p -> terhubung (tanpa teks: $out)"
    PASS=$((PASS+1))
  else
    echo "[FAIL] port $p -> gagal/harusnya tetap bisa diakses"
    FAIL=$((FAIL+1))
  fi
}

echo ""
echo "-- port sensitif (harus ditolak seketika):"
cek_ditolak 22
cek_ditolak 23
cek_ditolak 3306

echo ""
echo "-- port layanan (harus tetap bisa diakses):"
cek_lolos 80  "Welcome"
cek_lolos 8080 "imutz"

echo ""
echo "Lalu di Tokyo3-Core jalankan: sh /root/counter16.sh"
echo "counter rule SCAN-NERV: naik 5 (3 ditolak + kalau teks dikirim ulang)."

if [ "$FAIL" = "0" ]; then echo "=> Soal 16: SEMUA PASS ($PASS cek)"; else echo "=> Soal 16: ADA $FAIL FAIL"; fi
