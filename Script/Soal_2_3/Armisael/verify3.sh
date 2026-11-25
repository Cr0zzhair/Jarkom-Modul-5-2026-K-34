#!/bin/bash
# ============================================================================
# verify3.sh — Verifikasi Soal 3 (routing statis antar-subnet)
#
# Jalankan di node Armisael:
#       sh verify3.sh
# Bukti soal: Armisael bisa ping Lilith, Sachiel, Comm-Net.
# ============================================================================

PASS=0; FAIL=0
echo "==> Verifikasi Soal 3 (routing) dari Armisael"

check_ping() {
  local name="$1" ip="$2"
  if ping -c 1 -W 2 "$ip" >/dev/null 2>&1; then
    echo "[PASS] ping $name ($ip)"; PASS=$((PASS+1))
  else
    echo "[FAIL] ping $name ($ip)"; FAIL=$((FAIL+1))
  fi
}

check_ping Lilith    192.228.4.74
check_ping Sachiel   192.228.3.130
check_ping Comm-Net  192.228.2.2

if [ "$FAIL" = "0" ]; then echo "=> Soal 3: SEMUA PASS (${PASS} cek)"; else echo "=> Soal 3: ADA ${FAIL} FAIL (${PASS} pass)"; fi
