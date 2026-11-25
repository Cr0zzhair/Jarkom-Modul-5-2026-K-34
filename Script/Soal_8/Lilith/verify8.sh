#!/bin/sh
# ============================================================================
# verify8.sh — Verifikasi Soal 8 (kondisi normal Pen-Pen & Tokyo3-Core)
# Jalankan di Lilith:  sh verify8.sh
# Cek: Pen-Pen:80 = "Welcome to", Tokyo3-Core:80 = "Welcome to",
#      Tokyo3-Core:8080 = "syifa imutz", port 22 ditolak seketika.
# ============================================================================

PASS=0; FAIL=0
echo "==> Verifikasi Soal 8 (kondisi normal) dari Lilith"

# pastikan ada nc
if ! command -v nc >/dev/null 2>&1; then
  echo "==> Install netcat-traditional di Lilith..."
  apt-get update -y >/dev/null 2>&1
  apt-get install -y netcat-traditional >/dev/null 2>&1
fi

check_response() {
  local name="$1" ip="$2" port="$3" expect="$4"
  local resp
  resp=$(nc -w 3 "$ip" "$port" </dev/null 2>/dev/null)
  if echo "$resp" | grep -qi "$expect"; then
    echo "[PASS] $name ($ip:$port) menjawab: \"$resp\""; PASS=$((PASS+1))
  else
    echo "[FAIL] $name ($ip:$port) tidak menjawab \"$expect\" (dapat: \"$resp\")"; FAIL=$((FAIL+1))
  fi
}

check_response "Pen-Pen:80"       192.228.3.194  80   "Welcome to"
check_response "Tokyo3-Core:80"    192.228.4.106  80   "Welcome to"
check_response "Tokyo3-Core:8080"  192.228.4.106  8080 "syifa"

# port yang tidak dilayani harus DITOLAK SEKETIKA (bukan menggantung)
T0=$(date +%s)
nc -z -w 3 192.228.3.194 22 >/dev/null 2>&1
RC=$?
T1=$(date +%s)
DUR=$((T1-T0))
if [ "$RC" != "0" ] && [ "$DUR" -lt 3 ]; then
  echo "[PASS] port 22 Pen-Pen ditolak seketika (${DUR}s, bukan menggantung)"; PASS=$((PASS+1))
else
  echo "[FAIL] port 22 Pen-Pen: rc=$RC durasi=${DUR}s (seharusnya gagal cepat)"; FAIL=$((FAIL+1))
fi

if [ "$FAIL" = "0" ]; then echo "=> Soal 8: SEMUA PASS (${PASS} cek)"; else echo "=> Soal 8: ADA ${FAIL} FAIL (${PASS} pass)"; fi
