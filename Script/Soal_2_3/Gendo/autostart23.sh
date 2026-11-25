#!/bin/bash
# ============================================================================
# autostart23.sh — AUTOSTART Soal 2 & 3: IP + forwarding + routing statis
#                  semua router OTOMATIS jalan setiap node di-start/reload GNS3.
#
# DIJALANKAN DI : node **Gendo** (cukup SEKALI)
# CARA PAKAI    : bash /root/autostart23.sh
#
# CARA KERJA:
#   Menulis /etc/network/interfaces di SEMUA 17 router (Gendo lokal + 16
#   router di-push via console GNS3). Image debnet memproses file ini setiap
#   container start (pola sama seperti Modul 3), berisi:
#     - IP statis tiap interface (address CIDR)
#     - gateway = default route ke atas (tiap router non-Gendo)
#     - Gendo  : eth0 dhcp (IP NAT1 otomatis) + MASQUERADE (NAT Soal 4 ikut
#               persist, pakai -o eth0 jadi tahan ganti IP NAT1)
#     - post-up: ip_forward + rute downstream (termasuk summarization)
#   Konfigurasi runtime SAAT INI tidak diubah — autostart berlaku mulai
#   node berikutnya di-restart.
#
# UJI  : stop -> start satu router di GNS3 -> `ip -br addr` harus tetap
#        terisi + `ip route` masih ada (tanpa jalankan script apa pun).
# CATATAN: firewall Soal 5 (INPUT/FORWARD DROP) TIDAK termasuk autostart
#          ini — setelah reload tetap jalankan gendo.sh.
# ============================================================================

set -u
GNS3="http://10.4.89.247"
GUSER="K-34"; GPASS="K-34@GNS3"
GH="10.4.89.247"

H="$(hostname -s)"
if [ "$H" != "Gendo" ]; then
  echo "[autostart23] node ini ($H) bukan Gendo — berhenti (jalankan di Gendo)."
  exit 1
fi

# ---------------- konten /etc/network/interfaces per router ----------------
GENDO_IF='auto lo
iface lo inet loopback

auto eth0
iface eth0 inet dhcp
    post-up iptables -t nat -C POSTROUTING -s 192.228.0.0/21 -o eth0 -j MASQUERADE 2>/dev/null || iptables -t nat -A POSTROUTING -s 192.228.0.0/21 -o eth0 -j MASQUERADE

auto eth1
iface eth1 inet static
    address 192.228.4.161/30

auto eth2
iface eth2 inet static
    address 192.228.4.153/30

auto eth3
iface eth3 inet static
    address 192.228.4.149/30

auto eth4
iface eth4 inet static
    address 192.228.4.145/30

auto eth5
iface eth5 inet static
    address 192.228.4.133/30

auto eth6
iface eth6 inet static
    address 192.228.4.125/30

auto eth7
iface eth7 inet static
    address 192.228.4.109/30

auto eth8
iface eth8 inet static
    address 192.228.4.105/30
    post-up sysctl -w net.ipv4.ip_forward=1
    post-up ip route replace 192.228.0.0/23 via 192.228.4.110
    post-up ip route replace 192.228.3.0/25 via 192.228.4.110
    post-up ip route replace 192.228.4.0/27 via 192.228.4.110
    post-up ip route replace 192.228.4.32/28 via 192.228.4.110
    post-up ip route replace 192.228.4.112/29 via 192.228.4.110
    post-up ip route replace 192.228.4.120/30 via 192.228.4.110
    post-up ip route replace 192.228.2.0/24 via 192.228.4.126
    post-up ip route replace 192.228.3.224/27 via 192.228.4.126
    post-up ip route replace 192.228.4.128/30 via 192.228.4.126
    post-up ip route replace 192.228.3.128/26 via 192.228.4.134
    post-up ip route replace 192.228.4.48/29 via 192.228.4.134
    post-up ip route replace 192.228.4.96/30 via 192.228.4.134
    post-up ip route replace 192.228.4.136/29 via 192.228.4.134
    post-up ip route replace 192.228.4.100/30 via 192.228.4.146
    post-up ip route replace 192.228.4.64/29 via 192.228.4.150
    post-up ip route replace 192.228.4.80/28 via 192.228.4.154
    post-up ip route replace 192.228.4.156/30 via 192.228.4.154
    post-up ip route replace 192.228.4.56/29 via 192.228.4.162
    post-up ip route replace 192.228.3.192/27 via 192.228.4.162
    post-up ip route replace 192.228.4.72/29 via 192.228.4.162
    post-up ip route replace 192.228.4.164/30 via 192.228.4.162
    post-up ip route replace 192.228.4.168/30 via 192.228.4.162
'
YUI_IF='auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address 192.228.4.110/30
    gateway 192.228.4.109

auto eth1
iface eth1 inet static
    address 192.228.3.1/25

auto eth2
iface eth2 inet static
    address 192.228.4.121/30

auto eth3
iface eth3 inet static
    address 192.228.4.117/30

auto eth4
iface eth4 inet static
    address 192.228.4.113/30
    post-up sysctl -w net.ipv4.ip_forward=1
    post-up ip route replace 192.228.4.0/27 via 192.228.4.114
    post-up ip route replace 192.228.0.0/23 via 192.228.4.118
    post-up ip route replace 192.228.4.32/28 via 192.228.4.122
'
SHINJI_IF='auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address 192.228.4.114/30
    gateway 192.228.4.113

auto eth1
iface eth1 inet static
    address 192.228.4.1/27
    post-up sysctl -w net.ipv4.ip_forward=1
'
REI_IF='auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address 192.228.4.118/30
    gateway 192.228.4.117

auto eth1
iface eth1 inet static
    address 192.228.0.1/23
    post-up sysctl -w net.ipv4.ip_forward=1
'
MARI_IF='auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address 192.228.4.122/30
    gateway 192.228.4.121

auto eth1
iface eth1 inet static
    address 192.228.4.33/28
    post-up sysctl -w net.ipv4.ip_forward=1
'
HIKARI_IF='auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address 192.228.4.126/30
    gateway 192.228.4.125

auto eth1
iface eth1 inet static
    address 192.228.2.1/24

auto eth2
iface eth2 inet static
    address 192.228.4.129/30
    post-up sysctl -w net.ipv4.ip_forward=1
    post-up ip route replace 192.228.3.224/27 via 192.228.4.130
'
KOWORU_IF='auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address 192.228.4.130/30
    gateway 192.228.4.129

auto eth1
iface eth1 inet static
    address 192.228.3.225/27
    post-up sysctl -w net.ipv4.ip_forward=1
'
ASUKA_IF='auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address 192.228.4.134/30
    gateway 192.228.4.133

auto eth1
iface eth1 inet static
    address 192.228.4.137/30

auto eth2
iface eth2 inet static
    address 192.228.4.141/30

auto eth3
iface eth3 inet static
    address 192.228.4.97/30
    post-up sysctl -w net.ipv4.ip_forward=1
    post-up ip route replace 192.228.3.128/26 via 192.228.4.138
    post-up ip route replace 192.228.4.48/29 via 192.228.4.142
'
KENSUKE_IF='auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address 192.228.3.129/26

auto eth1
iface eth1 inet static
    address 192.228.4.138/30
    gateway 192.228.4.137
    post-up sysctl -w net.ipv4.ip_forward=1
'
RITSUKO_IF='auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address 192.228.4.49/29

auto eth1
iface eth1 inet static
    address 192.228.4.142/30
    gateway 192.228.4.141
    post-up sysctl -w net.ipv4.ip_forward=1
'
KAJI_IF='auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address 192.228.4.146/30
    gateway 192.228.4.145

auto eth1
iface eth1 inet static
    address 192.228.4.101/30
    post-up sysctl -w net.ipv4.ip_forward=1
'
MISATO_IF='auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address 192.228.4.150/30
    gateway 192.228.4.149

auto eth1
iface eth1 inet static
    address 192.228.4.65/29
    post-up sysctl -w net.ipv4.ip_forward=1
'
SHIGERU_IF='auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address 192.228.4.154/30
    gateway 192.228.4.153

auto eth1
iface eth1 inet static
    address 192.228.4.157/30

auto eth2
iface eth2 inet static
    address 192.228.4.81/29
    post-up sysctl -w net.ipv4.ip_forward=1
    post-up ip route replace 192.228.4.88/29 via 192.228.4.158
'
MAKOTO_IF='auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address 192.228.4.158/30
    gateway 192.228.4.157

auto eth1
iface eth1 inet static
    address 192.228.4.89/29
    post-up sysctl -w net.ipv4.ip_forward=1
'
FUYUTSUKI_IF='auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address 192.228.4.162/30
    gateway 192.228.4.161

auto eth1
iface eth1 inet static
    address 192.228.4.165/30

auto eth2
iface eth2 inet static
    address 192.228.4.169/30

auto eth3
iface eth3 inet static
    address 192.228.4.57/29
    post-up sysctl -w net.ipv4.ip_forward=1
    post-up ip route replace 192.228.3.192/27 via 192.228.4.166
    post-up ip route replace 192.228.4.72/29 via 192.228.4.170
'
MAYA_IF='auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address 192.228.4.166/30
    gateway 192.228.4.165

auto eth1
iface eth1 inet static
    address 192.228.3.193/27
    post-up sysctl -w net.ipv4.ip_forward=1
'
TOJI_IF='auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address 192.228.4.170/30
    gateway 192.228.4.169

auto eth1
iface eth1 inet static
    address 192.228.4.73/29
    post-up sysctl -w net.ipv4.ip_forward=1
'

# ---------------- [1] GENDO lokal ----------------
echo "===== [1] Tulis /etc/network/interfaces di GENDO (lokal) ====="
printf '%s' "$GENDO_IF" > /etc/network/interfaces
echo "AUTOSTART-OK Gendo" > /tmp/autostart-Gendo.log
echo "  -> Gendo: selesai"

# ---------------- [2] LOGIN API + DAFTAR CONSOLE ----------------
echo
echo "===== [2] Login API GNS3 + daftar console ====="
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

# ---------------- [3] PUSH 16 ROUTER (PARALEL) ----------------
NODES="Gendo"
push_ifaces() {   # $1=node  $2=isi interfaces
  local n=$1 content="$2" port b64
  port=$(awk -v N="$n" 'tolower($1)==tolower(N){print $2}' /tmp/nodes.txt)
  if [ -z "$port" ]; then echo "  !! $n: console tidak ditemukan"; return; fi
  b64=$(printf '%s' "$content" | base64 -w 0)
  {
    sleep 1
    echo "echo $b64 | base64 -d > /etc/network/interfaces"
    echo "echo 'AUTOSTART-OK $n'"
    sleep 8
  } | timeout 30 nc $GH $port > "/tmp/autostart-$n.log" 2>&1 &
  NODES="$NODES $n"
  echo "  -> $n: interfaces dikirim ke console :$port"
}

echo
echo "===== [3] Push /etc/network/interfaces ke 16 router (paralel) ====="
push_ifaces Yui       "$YUI_IF"
push_ifaces Shinji    "$SHINJI_IF"
push_ifaces Rei       "$REI_IF"
push_ifaces Mari      "$MARI_IF"
push_ifaces Hikari    "$HIKARI_IF"
push_ifaces Koworu    "$KOWORU_IF"
push_ifaces Asuka     "$ASUKA_IF"
push_ifaces Kensuke   "$KENSUKE_IF"
push_ifaces Ritsuko   "$RITSUKO_IF"
push_ifaces Kaji      "$KAJI_IF"
push_ifaces Misato    "$MISATO_IF"
push_ifaces Shigeru   "$SHIGERU_IF"
push_ifaces Makoto    "$MAKOTO_IF"
push_ifaces Fuyutsuki "$FUYUTSUKI_IF"
push_ifaces Maya      "$MAYA_IF"
push_ifaces Toji      "$TOJI_IF"
wait

# ---------------- [4] PENGECEKAN ----------------
echo
echo "===== [4] PENGECEKAN ====="
OK=0; BAD=0
for n in $NODES; do
  if grep -q "AUTOSTART-OK" "/tmp/autostart-$n.log" 2>/dev/null; then
    echo "  [OK]   $n"; OK=$((OK+1))
  else
    echo "  [FAIL] $n  (detail: /tmp/autostart-$n.log)"; BAD=$((BAD+1))
  fi
done
echo "=> HASIL: $OK OK / $BAD FAIL (dari 17 router)"
echo
echo "AUTOSTART AKTIF. Uji: stop -> start satu router di GNS3,"
echo "lalu cek 'ip -br addr' + 'ip route' — harus terisi otomatis."
echo "Catatan: firewall Soal 5 tetap lewat gendo.sh setelah reload."
