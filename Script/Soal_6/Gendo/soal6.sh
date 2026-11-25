#!/bin/bash
# ============================================================================
# soal6.sh — SOAL 6 [K-34]: set IP statis + gateway PERMANEN untuk 25 node
#            non-router, dijalankan DARI GENDO (menembak semua node sekaligus
#            lewat port console GNS3, pola sama seperti soal1.sh Modul 3).
#
# CARA PAKAI (hanya di Gendo):
#   bash /root/soal6.sh
#
# Apa yang dilakukan:
#   [1/2] Login API GNS3 -> ambil nama + port console semua node docker.
#   [2/2] Kirim konfigurasi (IP + gateway + DNS + /etc/network/interfaces)
#         ke console tiap node non-router secara PARALEL.
#   Setiap console node akan menampilkan: "===== <nama> SELESAI ====="
#   + IP-nya + [OK] gateway + [OK] internet.
# ============================================================================

set -u
GNS3="http://10.4.89.247"
GUSER="K-34"; GPASS="K-34@GNS3"
GH="10.4.89.247"

# Guard: hanya boleh jalan di Gendo
H="$(hostname -s)"
if [ "$H" != "Gendo" ]; then
  echo "[soal6] node ini ($H) bukan Gendo — berhenti (jalankan di Gendo)."
  exit 1
fi

echo "===== [1/2] Login API GNS3 + ambil daftar node & port console ====="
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

# ============ [2/2] SET IP STATIS 25 NODE NON-ROUTER (via console) ============
NODES=""
# remote <nama-node> <ip> <prefix> <netmask> <gateway>
remote() {
  local n=$1 ip=$2 pfx=$3 mask=$4 gw=$5
  local port
  port=$(awk -v N="$n" 'tolower($1)==tolower(N){print $2}' /tmp/nodes.txt)
  if [ -z "$port" ]; then echo "  !! $n: port console tidak ditemukan"; return; fi
  {
    sleep 1
    echo "printf '%s\n' 'auto lo' 'iface lo inet loopback' 'auto eth0' 'iface eth0 inet static' '    address $ip/$pfx' '    netmask $mask' '    gateway $gw' > /etc/network/interfaces"
    echo "echo 'nameserver 8.8.8.8' > /etc/resolv.conf"
    echo "ip addr flush dev eth0; ip addr add $ip/$pfx dev eth0; ip link set eth0 up; ip route del default 2>/dev/null; ip route add default via $gw"
    echo "echo; echo '===== $n SELESAI ($ip) ====='; ip -br a | grep eth0; ping -c2 -W2 $gw >/dev/null 2>&1 && echo '[OK] gateway $gw' || echo '[GAGAL] gateway'; ping -c2 -W2 8.8.8.8 >/dev/null 2>&1 && echo '[OK] internet' || echo '[GAGAL] internet'"
    sleep 12
  } | timeout 40 nc $GH $port > "/tmp/soal6-$n.log" 2>&1 &
  NODES="$NODES $n"
  echo "  -> $n ($ip) dikirim ke console :$port"
}

echo "===== [2/2] Set IP statis 25 node non-router (paralel dari Gendo) ====="

# --- Switch-Quarters (Rei) ---
remote Quarters        192.228.0.2   23 255.255.254.0   192.228.0.1
# --- Switch-Comm (Hikari) ---
remote Comn-Net        192.228.2.2   24 255.255.255.0   192.228.2.1
# --- Switch-Hangar (Yui) ---
remote Hangar-Crew     192.228.3.2   25 255.255.255.128 192.228.3.1
# --- Switch-Bunker (Kensuke) ---
remote Sachiel         192.228.3.130 26 255.255.255.192 192.228.3.129
# --- Switch-Medic (Maya) ---
remote Pen-Pen         192.228.3.194 27 255.255.255.224 192.228.3.193
remote Medic-Bay       192.228.3.195 27 255.255.255.224 192.228.3.193
# --- Switch-Relay (Kaworu) ---
remote Relay-Node      192.228.3.226 27 255.255.255.224 192.228.3.225
# --- Switch-Garden (Shinji) ---
remote Garden-Staff    192.228.4.2   27 255.255.255.224 192.228.4.1
# --- Switch-Dock (Mari) ---
remote Dock-Crew       192.228.4.34  28 255.255.255.240 192.228.4.33
# --- Switch-Lab (Ritsuko) ---
remote Entry-Plug      192.228.4.50  29 255.255.255.248 192.228.4.49
remote Dummy-Plug      192.228.4.51  29 255.255.255.248 192.228.4.49
# --- Switch-Terminal (Fuyutsuki) ---
remote Magi-Casper     192.228.4.58  29 255.255.255.248 192.228.4.57
remote Magi-Balthasar  192.228.4.59  29 255.255.255.248 192.228.4.57
remote Magi-Melchior   192.228.4.60  29 255.255.255.248 192.228.4.57
# --- Switch-Cage (Misato) ---
remote Unit-01         192.228.4.66  29 255.255.255.248 192.228.4.65
remote Unit-02         192.228.4.67  29 255.255.255.248 192.228.4.65
remote Unit-00         192.228.4.68  29 255.255.255.248 192.228.4.65
# --- Switch-Dogma (Toji) ---
remote Lilith          192.228.4.74  29 255.255.255.248 192.228.4.73
remote Adam            192.228.4.75  29 255.255.255.248 192.228.4.73
# --- Switch-Monolith (Shigeru) ---
remote Zeruel          192.228.4.82  29 255.255.255.248 192.228.4.81
remote Armisael       192.228.4.83  29 255.255.255.248 192.228.4.81
# --- Switch-Radar (Makoto) ---
remote Radar-Array     192.228.4.90  29 255.255.255.248 192.228.4.89
# --- Switch-Archive (Asuka) ---
remote Archive-Vault   192.228.4.98  30 255.255.255.252 192.228.4.97
# --- Switch-Intel (Kaji) ---
remote Spy             192.228.4.102 30 255.255.255.252 192.228.4.101
# --- Switch-Cmd (Gendo) ---
remote Tokyo3-Core     192.228.4.106 30 255.255.255.252 192.228.4.105

wait

echo
echo "===== PENGECEKAN (output console tiap node dibaca balik) ====="
OK=0; BAD=0
for n in $NODES; do
  if grep -q "\[OK\] gateway" "/tmp/soal6-$n.log" 2>/dev/null; then
    echo "  [OK]   $n"; OK=$((OK+1))
  else
    echo "  [FAIL] $n  (detail: /tmp/soal6-$n.log)"; BAD=$((BAD+1))
  fi
done
echo "=> HASIL: $OK OK / $BAD FAIL (dari 25 node)"
touch /tmp/.soal6-done

echo
echo "===== SELESAI: 25 node non-runner terkonfigurasi dari Gendo ====="
echo "Bukti: buka console node mana pun -> '===== <nama> SELESAI' + IP + [OK] gateway"
echo "Uji dari Gendo : ping 192.228.4.66 (Unit-01), ping 192.228.4.74 (Lilith), dst."
echo "Uji permanen   : stop/start salah satu node -> IP harus tetap ada (/etc/network/interfaces)."
