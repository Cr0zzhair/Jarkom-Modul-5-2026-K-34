#!/bin/sh
# ============================================================================
# verify18.sh — Verifikasi Soal 18 (Gerbang Monolith & Radar).
# Jalankan di node masing-masing:  sh verify18.sh
#   - Magi-Casper (Terminal) : ping Zeruel  HARUS BERHASIL (pengecualian)
#   - Lilith       (luar)    : ping Zeruel  HARUS GAGAL  (ditolak gerbang)
#   - Zeruel       (zona)    : ping Lilith  HARUS BERHASIL (zona keluar bebas)
# ============================================================================

PASS=0; FAIL=0

# cek <ip> <harus:berhasil/gagal> <ket>
ping_cek() {
  ip="$1"; harus="$2"; ket="$3"
  ping -c2 -W2 "$ip" >/dev/null 2>&1; rc=$?
  if [ "$harus" = "berhasil" ]; then
    if [ "$rc" -eq 0 ]; then echo "[PASS] ping $ket — berhasil"; PASS=$((PASS+1))
    else echo "[FAIL] ping $ket — HARUSNYA berhasil (rc=$rc)"; FAIL=$((FAIL+1)); fi
  else
    if [ "$rc" -ne 0 ]; then echo "[PASS] ping $ket — gagal/ditolak (sesuai aturan)"; PASS=$((PASS+1))
    else echo "[FAIL] ping $ket — HARUSNYA ditolak, malah berhasil"; FAIL=$((FAIL+1)); fi
  fi
}

ZERUEL=192.228.4.82
LILITH=192.228.4.74

echo "==> Verifikasi Soal 18 dari $(hostname -s)"
case "$(hostname -s)" in
  Magi-Casper|Casper)
    ping_cek "$ZERUEL" berhasil "Casper (Terminal) -> Zeruel (zona): harus lolos (pengecualian ping Terminal)" ;;
  Lilith)
    ping_cek "$ZERUEL" gagal "Lilith (luar zona) -> Zeruel: harus DITOLAK gerbang" ;;
  Zeruel)
    ping_cek "$LILITH" berhasil "Zeruel (zona) -> Lilith: harus lolos (zona keluar bebas)" ;;
  *)
    echo "Jalankan script ini di Magi-Casper, Lilith, atau Zeruel."
    exit 1 ;;
esac

if [ "$FAIL" = "0" ]; then
  echo "=> Soal 18 ($(hostname -s)): PASS"
  exit 0
else
  echo "=> Soal 18 ($(hostname -s)): ADA $FAIL FAIL"
  exit 1
fi
