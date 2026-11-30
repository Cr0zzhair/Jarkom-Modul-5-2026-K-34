#!/bin/sh
# ============================================================================
# verify13.sh - Verifikasi Soal 13 (Brankas Balthasar)
#   - Unit-01  (Pilot)     : nc 5000/5001 = sukses
#   - Lilith               : nc 5000/5001 = DITOLAK SEKETIKA (connection refused)
#   - Melchior (satu switch): nc 5000/5001 = DITOLAK SEKETIKA
# Jalankan di node masing-masing:  sh verify13.sh
# Aturan: sukses       -> exit 0 cepat; ditolak seketika -> exit cepat + "refused";
#         menggantung/timeout           = MASALAH (port di-DROP, bukan REJECT).
# ============================================================================

BA=192.228.4.59   # Magi-Balthasar

PASS=0; FAIL=0
echo "==> Verifikasi Soal 13 dari $(hostname -s) ke Balthasar $BA"

if ! command -v nc >/dev/null 2>&1; then
  apt-get update -y >/dev/null 2>&1
  apt-get install -y netcat-traditional >/dev/null 2>&1
fi

# cek <harus-sukses:yes/no> ; hasil dianggap SEKETIKA kalau selesai < 3 detik
# dan bukan timeout. nc tradisional: exit 0 = connect+input terkirim,
# exit 1 (refused/reset) = ditolak seketika.
cek() {
  local nm="$1" port="$2" harus="$3" t0 rc
  t0=$(date +%s)
  echo "tes-soal13 dari $(hostname -s)" | nc -w 2 "$BA" "$port" >/dev/null 2>&1
  rc=$?
  local dt=$(( $(date +%s) - t0 ))
  if [ "$harus" = "y" ]; then
    if [ $rc -eq 0 ]; then echo "[PASS] $nm ke $BA:$port, sukses"; PASS=$((PASS+1)); return
    else echo "[FAIL] $nm ke $BA:$port, harusnya sukses (rc=$rc)"; FAIL=$((FAIL+1)); return; fi
  else
    if [ $rc -eq 1 ]; then
      if [ $dt -le 2 ]; then
        echo "[PASS] $nm ke $BA:$port, DITOLAK SEKETIKA (${dt}s)"; PASS=$((PASS+1)); return
      fi
      echo "[FAIL] $nm ke $BA:$port, ditolak TAPI lambat (${dt}s, pakai DROP bukan REJECT)"
    elif [ $rc -eq 0 ]; then
      echo "[FAIL] $nm ke $BA:$port, HARUSNYA DITOLAK, malah sukses"
    else
      echo "[FAIL] $nm ke $BA:$port, menggantung/timeout (rc=$rc) = di-DROP, bukan REJECT"
    fi
  fi
  FAIL=$((FAIL+1))
}

# Prasyarat: listener Balthasar 5000+5001 harus hidup dulu (soal7.sh).
if [ "$(hostname -s)" = "Unit-01" ]; then
  cek "Unit-01"  5000 y
  cek "Unit-01"  5001 y
elif [ "$(hostname -s)" = "Lilith" ]; then
  cek "Lilith"   5000 n
  cek "Lilith"   5001 n
elif [ "$(hostname -s)" = "Magi-Melchior" ] || [ "$(hostname -s)" = "Melchior" ]; then
  cek "Melchior" 5000 n
  cek "Melchior" 5001 n
else
  echo "Jalankan script ini di Unit-01, Lilith, atau Melchior."
  exit 1
fi

echo ""
echo "Catatan Balthasar tetap bisa ping 8.8.8.8 (rule ESTABLISHED,RELATED di atas):"
echo "  jalankan 'ping -c2 8.8.8.8' di Balthasar untuk bukti tambahan."

if [ "$FAIL" = "0" ]; then echo "=> Soal 13: SEMUA PASS"; else echo "=> Soal 13: ADA $FAIL FAIL"; fi
