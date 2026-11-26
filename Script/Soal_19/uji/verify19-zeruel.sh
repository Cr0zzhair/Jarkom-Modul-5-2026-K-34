#!/bin/sh
# ============================================================================
# verify19-zeruel.sh — Verifikasi Soal 19 dari sisi ZERUEL (harus tetap normal).
# Jalankan di **Zeruel**:  sh verify19-zeruel.sh
#   - ping Seele (8.8.8.8)      HARUS BERHASIL  (tidak ikut terhukum)
#   - ping Lilith (192.228.4.74) HARUS BERHASIL
#   - ping Armisael (.83)        HARUS GAGAL   (dia terisolasi; sisi masuk blok)
# ============================================================================

PASS=0; FAIL=0
echo "==> Verifikasi Soal 19 dari Zeruel"

p() { harus="$3"; ping -c2 -W2 "$2" >/dev/null 2>&1; rc=$?
  if [ "$harus" = "ok" ] && [ $rc -eq 0 ]; then echo "[PASS] $1"; PASS=$((PASS+1));
  elif [ "$harus" = "gagal" ] && [ $rc -ne 0 ]; then echo "[PASS] $1 (ditolak, sesuai aturan)"; PASS=$((PASS+1));
  else echo "[FAIL] $1"; FAIL=$((FAIL+1)); fi
}

p "ping Seele       : " 8.8.8.8        ok
p "ping Lilith      : " 192.228.4.74  ok
p "ping Armisael    : " 192.228.4.83  gagal

if [ "$FAIL" = "0" ]; then echo "=> Soal 19 (Zeruel): PASS"; else echo "=> Soal 19 (Zeruel): ADA $FAIL FAIL"; fi
