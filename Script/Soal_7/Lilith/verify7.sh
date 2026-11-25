#!/bin/sh
# ============================================================================
# verify7.sh — Verifikasi Soal 7 (listener MAGI)
# Jalankan di Lilith:  sh verify7.sh
# Cek koneksi + kirim pesan tes ke tiap port listener MAGI.
# Pesan yang diterima akan tampil di console/log tiap node MAGI.
# ============================================================================

PASS=0; FAIL=0
echo "==> Verifikasi Soal 7 (MAGI listener) dari Lilith"

# pastikan ada nc
if ! command -v nc >/dev/null 2>&1; then
  echo "==> Install netcat-traditional di Lilith..."
  apt-get update -y >/dev/null 2>&1
  apt-get install -y netcat-traditional >/dev/null 2>&1
fi

check_port() {
  local name="$1" ip="$2" port="$3"
  if echo "tes-dari-verify7 ($name)" | nc -w 2 "$ip" "$port" >/dev/null 2>&1; then
    echo "[PASS] kirim ke $name ($ip:$port)"; PASS=$((PASS+1))
  else
    echo "[FAIL] kirim ke $name ($ip:$port)"; FAIL=$((FAIL+1))
  fi
}

check_port "Magi-Casper:5000"     192.228.4.58 5000
check_port "Magi-Balthasar:5000"  192.228.4.59 5000
check_port "Magi-Balthasar:5001"  192.228.4.59 5001
check_port "Magi-Melchior:5000"   192.228.4.60 5000

echo ""
echo "Catatan: pesan tes di atas juga tampil di console/log tiap MAGI"
echo "        (cek /root/terima-*.log di Casper/Balthasar/Melchior)."

if [ "$FAIL" = "0" ]; then echo "=> Soal 7: SEMUA PASS (${PASS} cek)"; else echo "=> Soal 7: ADA ${FAIL} FAIL (${PASS} pass)"; fi
