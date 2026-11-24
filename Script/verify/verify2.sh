#!/bin/bash
# ============================================================================
# verify2.sh — Verifikasi Soal 2 (IP interface + IP forwarding + ping link)
#
# Jalankan di SEMUA 17 router:
#       sh verify2.sh
# Cek: ip_forward = 1, lalu ping semua tetangga link (dua arah tercakup
# karena dijalankan di semua router).
# ============================================================================

HOST="$(echo "${1:-$(hostname)}" | tr 'A-Z' 'a-z')"
PASS=0; FAIL=0

echo "==> Verifikasi Soal 2 dari node: ${HOST}"

# cek forwarding
if [ "$(cat /proc/sys/net/ipv4/ip_forward 2>/dev/null)" = "1" ]; then
  echo "[PASS] ip_forward = 1"; PASS=$((PASS+1))
else
  echo "[FAIL] ip_forward != 1 (aktifkan: sysctl -w net.ipv4.ip_forward=1)"; FAIL=$((FAIL+1))
fi

check_ping() {
  local name="$1" ip="$2"
  if ping -c 1 -W 2 "$ip" >/dev/null 2>&1; then
    echo "[PASS] ping $name ($ip)"; PASS=$((PASS+1))
  else
    echo "[FAIL] ping $name ($ip)"; FAIL=$((FAIL+1))
  fi
}

case "$HOST" in
  gendo)
    check_ping Yui       192.228.4.110
    check_ping Hikari    192.228.4.126
    check_ping Asuka     192.228.4.134
    check_ping Kaji      192.228.4.146
    check_ping Misato    192.228.4.150
    check_ping Shigeru   192.228.4.154
    check_ping Fuyutsuki 192.228.4.162
    ;;
  yui)
    check_ping Gendo  192.228.4.109
    check_ping Shinji 192.228.4.114
    check_ping Rei    192.228.4.118
    check_ping Mari   192.228.4.122
    ;;
  shinji) check_ping Yui 192.228.4.113 ;;
  rei)    check_ping Yui 192.228.4.117 ;;
  mari)   check_ping Yui 192.228.4.121 ;;
  hikari)
    check_ping Gendo  192.228.4.125
    check_ping Kaworu 192.228.4.130
    ;;
  kaworu|koworu) check_ping Hikari 192.228.4.129 ;;
  asuka)
    check_ping Gendo   192.228.4.133
    check_ping Kensuke 192.228.4.138
    check_ping Ritsuko 192.228.4.142
    ;;
  kensuke) check_ping Asuka 192.228.4.137 ;;
  ritsuko) check_ping Asuka 192.228.4.141 ;;
  kaji)    check_ping Gendo 192.228.4.145 ;;
  misato)  check_ping Gendo 192.228.4.149 ;;
  shigeru)
    check_ping Gendo  192.228.4.153
    check_ping Makoto 192.228.4.158
    ;;
  makoto) check_ping Shigeru 192.228.4.157 ;;
  fuyutsuki)
    check_ping Gendo 192.228.4.161
    check_ping Maya  192.228.4.166
    check_ping Toji  192.228.4.170
    ;;
  maya) check_ping Fuyutsuki 192.228.4.165 ;;
  toji) check_ping Fuyutsuki 192.228.4.169 ;;
  *)
    echo "ERROR: hostname '$HOST' tidak dikenali. Jalankan: sh verify2.sh <nama>"
    exit 1
    ;;
esac

echo "--- ip -br addr ---"
ip -br addr
echo "-------------------"
if [ "$FAIL" = "0" ]; then echo "=> Soal 2: SEMUA PASS (${PASS} cek)"; else echo "=> Soal 2: ADA ${FAIL} FAIL (${PASS} pass)"; fi
