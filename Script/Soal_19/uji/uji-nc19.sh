#!/bin/bash
# ============================================================================
# uji-nc19.sh — SOAL 19: uji nc (TCP) bukti isolasi Armisael.
# Jalankan di **Armisael** atau di **Zeruel**:   sh /root/uji-nc19.sh
# Script tahu posisinya dari hostname:
#
#   dari ARMISAEL (terisolasi) — semua HARUS GAGAL:
#     nc Seele 8.8.8.8:53, Zeruel:9000, Lilith:9000
#   dari ZERUEL (bebas) — semua HARUS BERHASIL:
#     nc Seele 8.8.8.8:53, Lilith:9000
#
# Prasyarat: listener 9000 menyala di Armisael, Zeruel, Lilith
#            (jalankan /root/listener17.sh di ketiganya SEBELUM isolasi).
# Catatan soal: sebagian node pakai nc busybox yang tak cetak error —
# script ini hanya pegang exit code (yang memang jadi patokan soal).
# ============================================================================

PASS=0; FAIL=0
HOST=$(hostname -s)

if ! command -v nc >/dev/null 2>&1; then
  apt-get update -y >/dev/null 2>&1
  apt-get install -y netcat-traditional >/dev/null 2>&1
fi

# nc_tes <tujuan-ip> <port> <harus:ok|gagal> <keterangan>
nc_tes() {
  ip="$1"; port="$2"; harus="$3"; ket="$4"
  timeout 6 sh -c "echo tes-19 | nc -w 2 $ip $port" >/dev/null 2>&1; rc=$?
  if [ "$harus" = "ok" ] && [ $rc -eq 0 ]; then
    echo "[PASS] $ket ($ip:$port) — koneksi sukses"; PASS=$((PASS+1))
  elif [ "$harus" = "gagal" ] && [ $rc -ne 0 ]; then
    echo "[PASS] $ket ($ip:$port) — gagal (sesuai aturan, exit=$rc)"; PASS=$((PASS+1))
  else
    echo "[FAIL] $ket ($ip:$port) — exit=$rc, harusnya $([ "$harus" = ok ] && echo sukses || echo gagal)"
    FAIL=$((FAIL+1))
  fi
}

SEELE=8.8.8.8
ZERUEL=192.228.4.82
LILITH=192.228.4.74

echo "==> Uji nc Soal 19 dari node: $HOST"

if [ "$HOST" = "Armisael" ]; then
  echo "--- semua HARUS GAGAL (terisolasi) ---"
  nc_tes "$SEELE"  53   gagal "nc ke Seele (TCP 53)"
  nc_tes "$ZERUEL" 9000 gagal "nc ke Zeruel (TCP 9000)"
  nc_tes "$LILITH" 9000 gagal "nc ke Lilith (TCP 9000)"
elif [ "$HOST" = "Zeruel" ]; then
  echo "--- semua HARUS BERHASIL (tak ikut terhukum) ---"
  nc_tes "$SEELE"  53   ok "nc ke Seele (TCP 53)"
  nc_tes "$LILITH" 9000 ok "nc ke Lilith (TCP 9000)"
else
  echo "Jalankan script ini di Armisael atau Zeruel."
  exit 1
fi

echo ""
if [ "$FAIL" = "0" ]; then
  echo "=> Soal 19 uji-nc ($HOST): SEMUA PASS"
else
  echo "=> Soal 19 uji-nc ($HOST): ADA $FAIL FAIL"
fi
