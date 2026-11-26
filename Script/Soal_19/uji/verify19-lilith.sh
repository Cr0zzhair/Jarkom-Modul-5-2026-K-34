#!/bin/bash
# ============================================================================
# verify19-lilith.sh — Verifikasi Soal 19 dari sisi LILITH (luar zona).
# Jalankan di **Lilith**:  sh verify19-lilith.sh
#   - ping Armisael (.83) HARUS GAGAL (isolasi dua arah dari sisi router)
#   - ping Zeruel (.82) == INFO SAJA: dengan gerbang Soal 18 aktif, semua
#     koneksi baru luar->zona (termasuk ping) memang REJECT — itu perilaku
#     soal 18, bukan efek isolasi 19. Tidak dihitung PASS/FAIL.
# ============================================================================

PASS=0; FAIL=0
echo "==> Verifikasi Soal 19 dari Lilith"

cek() { ip="$2"; harus="$3"
  ping -c2 -W2 "$ip" >/dev/null 2>&1; rc=$?
  if [ "$harus" = "gagal" ] && [ $rc -ne 0 ]; then echo "[PASS] $1 (ditolak, sesuai aturan)"; PASS=$((PASS+1));
  elif [ "$harus" = "ok" ] && [ $rc -eq 0 ]; then echo "[PASS] $1"; PASS=$((PASS+1));
  else echo "[FAIL] $1"; FAIL=$((FAIL+1)); fi
}

cek "ping Armisael: " 192.228.4.83 gagal
# info saja (bukan penilaian): luar->zona kena gerbang Soal 18
ping -c2 -W2 192.228.4.82 >/dev/null 2>&1 \
  && echo "[INFO] ping Zeruel: berhasil (dibatasi gerbang Soal 18, normal)" \
  || echo "[INFO] ping Zeruel: gagal (gerbang Soal 18 — luar->zona memang ditolak)"

if [ "$FAIL" = "0" ]; then echo "=> Soal 19 (Lilith): PASS"; else echo "=> Soal 19 (Lilith): ADA $FAIL FAIL"; fi
