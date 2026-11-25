#!/bin/bash
# ============================================================================
# soal23.sh — SOAL 2 & 3 [K-34]: set IP interface + IP forwarding + routing
#             statis untuk 17 router, dijalankan DARI GENDO (push ke console
#             tiap router lewat port GNS3, pola sama seperti soal6.sh/Modul 3).
#
# CARA PAKAI (hanya di Gendo):
#   bash /root/soal23.sh
#
# Apa yang dilakukan:
#   [1/4] Konfigurasi Gendo LOKAL (eth1..eth8 + forwarding + 22 rute downstream).
#   [2/4] Login API GNS3 -> ambil nama + port console semua node docker.
#   [3/4] Push config 16 router lain (PARALEL via nc ke console masing-masing).
#   [4/4] Baca balik output console tiap router -> lapor [OK]/[FAIL] per router.
#
# Idempoten: aman dijalankan ulang (kalau ada FAIL karena race parallel,
# jalankan lagi sekali).
# ============================================================================

set -u
GNS3="http://10.4.89.247"
GUSER="K-34"; GPASS="K-34@GNS3"
GH="10.4.89.247"

# Guard: hanya boleh jalan di Gendo
H="$(hostname -s)"
if [ "$H" != "Gendo" ]; then
  echo "[soal23] node ini ($H) bukan Gendo — berhenti (jalankan di Gendo)."
  exit 1
fi

# ============ [1/4] KONFIGURASI GENDO (LOKAL) ============
echo "===== [1/4] Konfigurasi Gendo (lokal) ====="
dhclient eth0 2>/dev/null || true    # eth0 = NAT1 (DHCP); penanganan penuh di gendo.sh
sysctl -w net.ipv4.ip_forward=1 >/dev/null

# --- IP interface eth1..eth8 (eth0 = NAT1/DHCP, tidak disentuh) ---
ip addr flush dev eth1; ip addr add 192.228.4.161/30 dev eth1; ip link set eth1 up
ip addr flush dev eth2; ip addr add 192.228.4.153/30 dev eth2; ip link set eth2 up
ip addr flush dev eth3; ip addr add 192.228.4.149/30 dev eth3; ip link set eth3 up
ip addr flush dev eth4; ip addr add 192.228.4.145/30 dev eth4; ip link set eth4 up
ip addr flush dev eth5; ip addr add 192.228.4.133/30 dev eth5; ip link set eth5 up
ip addr flush dev eth6; ip addr add 192.228.4.125/30 dev eth6; ip link set eth6 up
ip addr flush dev eth7; ip addr add 192.228.4.109/30 dev eth7; ip link set eth7 up
ip addr flush dev eth8; ip addr add 192.228.4.105/30 dev eth8; ip link set eth8 up

# --- rute downstream (diringkas; default ke NAT1 via DHCP, tidak ditulis manual) ---
ip route replace 192.228.0.0/23   via 192.228.4.110   # Quarters via Yui
ip route replace 192.228.3.0/25   via 192.228.4.110   # Hangar via Yui
ip route replace 192.228.4.0/27   via 192.228.4.110   # Garden via Yui
ip route replace 192.228.4.32/28  via 192.228.4.110   # Dock via Yui
ip route replace 192.228.4.112/29 via 192.228.4.110   # Yui-Shinji + Yui-Rei (ringkas)
ip route replace 192.228.4.120/30 via 192.228.4.110   # Yui-Mari
ip route replace 192.228.2.0/24   via 192.228.4.126   # Comm via Hikari
ip route replace 192.228.3.224/27 via 192.228.4.126  # Relay via Hikari
ip route replace 192.228.4.128/30 via 192.228.4.126   # Hikari-Kaworu
ip route replace 192.228.3.128/26 via 192.228.4.134   # Bunker via Asuka
ip route replace 192.228.4.48/29  via 192.228.4.134   # Lab via Asuka
ip route replace 192.228.4.96/30  via 192.228.4.134   # Archive via Asuka
ip route replace 192.228.4.136/29 via 192.228.4.134   # Asuka-Kensuke + Asuka-Ritsuko (ringkas)
ip route replace 192.228.4.100/30 via 192.228.4.146   # Intel via Kaji
ip route replace 192.228.4.64/29  via 192.228.4.150   # Cage via Misato
ip route replace 192.228.4.80/28  via 192.228.4.154   # Monolith + Radar via Shigeru (ringkas)
ip route replace 192.228.4.156/30 via 192.228.4.154   # Shigeru-Makoto
ip route replace 192.228.4.56/29  via 192.228.4.162   # Terminal via Fuyutsuki
ip route replace 192.228.3.192/27 via 192.228.4.162   # Medic via Fuyutsuki
ip route replace 192.228.4.72/29  via 192.228.4.162   # Dogma via Fuyutsuki
ip route replace 192.228.4.164/30 via 192.228.4.162   # Fuyutsuki-Maya
ip route replace 192.228.4.168/30 via 192.228.4.162   # Fuyutsuki-Toji

# cek Gendo + catat ke log (masuk ringkasan nanti)
NODES="Gendo"
{
  echo "===== Gendo ROUTER SELESAI ====="
  ping -c2 -W2 192.228.4.110 >/dev/null 2>&1 && echo "[OK] parent 192.228.4.110" || echo "[GAGAL] parent"
} | tee /tmp/soal23-Gendo.log

# ============ [2/4] LOGIN API + DAFTAR NODE ============
echo
echo "===== [2/4] Login API GNS3 + ambil port console ====="
apt-get update -qq >/dev/null 2>&1 || true
apt-get install -y -qq curl jq >/dev/null 2>&1 || true

TOKEN=""
for i in $(seq 1 10); do
  TOKEN=$(curl -s -m 5 -X POST $GNS3/v3/access/users/authenticate \
    -H 'Content-Type: application/json' \
    -d "{\"username\":\"$GUSER\",\"password\":\"$GPASS\"}" | jq -r '.access_token // empty')
  [ -n "$TOKEN" ] && break
  echo "  menunggu jaringan siap... ($i)"; sleep 3
done
[ -z "$TOKEN" ] && { echo "!! gagal login ke API GNS3"; exit 1; }

PIDX=$(curl -s -m 5 $GNS3/v3/projects -H "Authorization: Bearer $TOKEN" \
  | jq -r '.[] | select(.name=="K-34-MODUL-5") | .project_id' | head -1)
[ -z "$PIDX" ] && { echo "!! project K-34-MODUL-5 tidak ditemukan"; exit 1; }

curl -s -m 5 $GNS3/v3/projects/$PIDX/nodes -H "Authorization: Bearer $TOKEN" \
  | jq -r '.[] | select(.node_type=="docker") | "\(.name) \(.console)"' > /tmp/nodes.txt
echo "  terdaftar $(wc -l < /tmp/nodes.txt) node docker"

# ============ [3/4] PUSH CONFIG 16 ROUTER (PARALEL) ============
# push_router <nama> <ip-parent-untuk-cek> <perintah> <perintah> ...
push_router() {
  local n=$1 parent=$2; shift 2
  local port c
  port=$(awk -v N="$n" 'tolower($1)==tolower(N){print $2}' /tmp/nodes.txt)
  if [ -z "$port" ]; then echo "  !! $n: port console tidak ditemukan"; return; fi
  {
    sleep 1
    echo "sysctl -w net.ipv4.ip_forward=1 >/dev/null"
    for c in "$@"; do echo "$c"; done
    sleep 5
    echo "echo; echo '===== $n ROUTER SELESAI ====='; ping -c2 -W2 $parent >/dev/null 2>&1 && echo '[OK] parent $parent' || echo '[GAGAL] parent'"
    sleep 12
  } | timeout 40 nc $GH $port > "/tmp/soal23-$n.log" 2>&1 &
  NODES="$NODES $n"
  echo "  -> $n dikirim ke console :$port"
}

echo
echo "===== [3/4] Push config 16 router (paralel dari Gendo) ====="

push_router Yui 192.228.4.109 \
  "ip addr flush dev eth0; ip addr add 192.228.4.110/30 dev eth0; ip link set eth0 up" \
  "ip addr flush dev eth1; ip addr add 192.228.3.1/25 dev eth1; ip link set eth1 up" \
  "ip addr flush dev eth2; ip addr add 192.228.4.121/30 dev eth2; ip link set eth2 up" \
  "ip addr flush dev eth3; ip addr add 192.228.4.117/30 dev eth3; ip link set eth3 up" \
  "ip addr flush dev eth4; ip addr add 192.228.4.113/30 dev eth4; ip link set eth4 up" \
  "ip route replace default via 192.228.4.109" \
  "ip route replace 192.228.4.0/27 via 192.228.4.114" \
  "ip route replace 192.228.0.0/23 via 192.228.4.118" \
  "ip route replace 192.228.4.32/28 via 192.228.4.122"

push_router Shinji 192.228.4.113 \
  "ip addr flush dev eth0; ip addr add 192.228.4.114/30 dev eth0; ip link set eth0 up" \
  "ip addr flush dev eth1; ip addr add 192.228.4.1/27 dev eth1; ip link set eth1 up" \
  "ip route replace default via 192.228.4.113"

push_router Rei 192.228.4.117 \
  "ip addr flush dev eth0; ip addr add 192.228.4.118/30 dev eth0; ip link set eth0 up" \
  "ip addr flush dev eth1; ip addr add 192.228.0.1/23 dev eth1; ip link set eth1 up" \
  "ip route replace default via 192.228.4.117"

push_router Mari 192.228.4.121 \
  "ip addr flush dev eth0; ip addr add 192.228.4.122/30 dev eth0; ip link set eth0 up" \
  "ip addr flush dev eth1; ip addr add 192.228.4.33/28 dev eth1; ip link set eth1 up" \
  "ip route replace default via 192.228.4.121"

push_router Hikari 192.228.4.125 \
  "ip addr flush dev eth0; ip addr add 192.228.4.126/30 dev eth0; ip link set eth0 up" \
  "ip addr flush dev eth1; ip addr add 192.228.2.1/24 dev eth1; ip link set eth1 up" \
  "ip addr flush dev eth2; ip addr add 192.228.4.129/30 dev eth2; ip link set eth2 up" \
  "ip route replace default via 192.228.4.125" \
  "ip route replace 192.228.3.224/27 via 192.228.4.130"

push_router Koworu 192.228.4.129 \
  "ip addr flush dev eth0; ip addr add 192.228.4.130/30 dev eth0; ip link set eth0 up" \
  "ip addr flush dev eth1; ip addr add 192.228.3.225/27 dev eth1; ip link set eth1 up" \
  "ip route replace default via 192.228.4.129"

push_router Asuka 192.228.4.133 \
  "ip addr flush dev eth0; ip addr add 192.228.4.134/30 dev eth0; ip link set eth0 up" \
  "ip addr flush dev eth1; ip addr add 192.228.4.137/30 dev eth1; ip link set eth1 up" \
  "ip addr flush dev eth2; ip addr add 192.228.4.141/30 dev eth2; ip link set eth2 up" \
  "ip addr flush dev eth3; ip addr add 192.228.4.97/30 dev eth3; ip link set eth3 up" \
  "ip route replace default via 192.228.4.133" \
  "ip route replace 192.228.3.128/26 via 192.228.4.138" \
  "ip route replace 192.228.4.48/29 via 192.228.4.142"

push_router Kensuke 192.228.4.137 \
  "ip addr flush dev eth0; ip addr add 192.228.3.129/26 dev eth0; ip link set eth0 up" \
  "ip addr flush dev eth1; ip addr add 192.228.4.138/30 dev eth1; ip link set eth1 up" \
  "ip route replace default via 192.228.4.137"

push_router Ritsuko 192.228.4.141 \
  "ip addr flush dev eth0; ip addr add 192.228.4.49/29 dev eth0; ip link set eth0 up" \
  "ip addr flush dev eth1; ip addr add 192.228.4.142/30 dev eth1; ip link set eth1 up" \
  "ip route replace default via 192.228.4.141"

push_router Kaji 192.228.4.145 \
  "ip addr flush dev eth0; ip addr add 192.228.4.146/30 dev eth0; ip link set eth0 up" \
  "ip addr flush dev eth1; ip addr add 192.228.4.101/30 dev eth1; ip link set eth1 up" \
  "ip route replace default via 192.228.4.145"

push_router Misato 192.228.4.149 \
  "ip addr flush dev eth0; ip addr add 192.228.4.150/30 dev eth0; ip link set eth0 up" \
  "ip addr flush dev eth1; ip addr add 192.228.4.65/29 dev eth1; ip link set eth1 up" \
  "ip route replace default via 192.228.4.149"

push_router Shigeru 192.228.4.153 \
  "ip addr flush dev eth0; ip addr add 192.228.4.154/30 dev eth0; ip link set eth0 up" \
  "ip addr flush dev eth1; ip addr add 192.228.4.157/30 dev eth1; ip link set eth1 up" \
  "ip addr flush dev eth2; ip addr add 192.228.4.81/29 dev eth2; ip link set eth2 up" \
  "ip route replace default via 192.228.4.153" \
  "ip route replace 192.228.4.88/29 via 192.228.4.158"

push_router Makoto 192.228.4.157 \
  "ip addr flush dev eth0; ip addr add 192.228.4.158/30 dev eth0; ip link set eth0 up" \
  "ip addr flush dev eth1; ip addr add 192.228.4.89/29 dev eth1; ip link set eth1 up" \
  "ip route replace default via 192.228.4.157"

push_router Fuyutsuki 192.228.4.161 \
  "ip addr flush dev eth0; ip addr add 192.228.4.162/30 dev eth0; ip link set eth0 up" \
  "ip addr flush dev eth1; ip addr add 192.228.4.165/30 dev eth1; ip link set eth1 up" \
  "ip addr flush dev eth2; ip addr add 192.228.4.169/30 dev eth2; ip link set eth2 up" \
  "ip addr flush dev eth3; ip addr add 192.228.4.57/29 dev eth3; ip link set eth3 up" \
  "ip route replace default via 192.228.4.161" \
  "ip route replace 192.228.3.192/27 via 192.228.4.166" \
  "ip route replace 192.228.4.72/29 via 192.228.4.170"

push_router Maya 192.228.4.165 \
  "ip addr flush dev eth0; ip addr add 192.228.4.166/30 dev eth0; ip link set eth0 up" \
  "ip addr flush dev eth1; ip addr add 192.228.3.193/27 dev eth1; ip link set eth1 up" \
  "ip route replace default via 192.228.4.165"

push_router Toji 192.228.4.169 \
  "ip addr flush dev eth0; ip addr add 192.228.4.170/30 dev eth0; ip link set eth0 up" \
  "ip addr flush dev eth1; ip addr add 192.228.4.73/29 dev eth1; ip link set eth1 up" \
  "ip route replace default via 192.228.4.169"

wait

# ============ [4/4] PENGECEKAN (baca balik console tiap router) ============
echo
echo "===== [4/4] PENGECEKAN (output console tiap router dibaca balik) ====="
OK=0; BAD=0
for n in $NODES; do
  if grep -q "\[OK\] parent" "/tmp/soal23-$n.log" 2>/dev/null; then
    echo "  [OK]   $n"; OK=$((OK+1))
  else
    echo "  [FAIL] $n  (detail: /tmp/soal23-$n.log)"; BAD=$((BAD+1))
  fi
done
echo "=> HASIL: $OK OK / $BAD FAIL (dari 17 router)"
touch /tmp/.soal23-done

echo
echo "===== SELESAI: 17 router terkonfigurasi dari Gendo ====="
echo "Bukti tiap router: console node -> '===== <nama> ROUTER SELESAI' + [OK] parent"
echo "Uji lanjutan    : verify2.sh di tiap router (ping semua tetangga link),"
echo "                  verify3.sh di Armisael (setelah node uji dapat IP)."
echo "Catatan         : kalau ada FAIL (race paralel), jalankan ulang script ini."
