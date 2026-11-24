#!/bin/bash
# ============================================================================
# router.sh — Soal 2 & 3 : IP interface + IP forwarding + routing statis
#
# CARA PAKAI:
#   Copy file INI (sama persis) ke /root semua 17 router, lalu jalankan:
#       sh /root/router.sh
#   Script membaca hostname-nya sendiri lalu memasang config yang sesuai.
#
#   (opsional) paksa nama node:   sh /root/router.sh gendo
#
# CATATAN:
#   - Gendo TIDAK diberi default route di sini (eth0 dapat DHCP dari NAT1,
#     default route otomatis diberikan oleh DHCP).
#   - Semua perintah idempoten (aman dijalankan ulang, tidak dobel).
# ============================================================================

HOST="$(echo "${1:-$(hostname)}" | tr 'A-Z' 'a-z')"

# --- aktifkan IP forwarding (idempoten) ---
sysctl -w net.ipv4.ip_forward=1 >/dev/null

# --- helper: tambah IP hanya jika belum ada (idempoten) ---
add_ip() {
  ip addr show dev "$2" 2>/dev/null | grep -q "$1" || ip addr add "$1" dev "$2"
}

# --- helper: pasang/ubah rute (idempoten) ---
add_route() {
  ip route replace "$1" via "$2"
}

echo "==> Konfigurasi node: ${HOST}"

case "$HOST" in
  gendo)
    # eth0 = NAT1: dapat IP via DHCP
    ( dhclient eth0 2>/dev/null || udhcpc -i eth0 2>/dev/null ) || true
    add_ip "192.228.4.161/30" eth1    # link ke Fuyutsuki
    add_ip "192.228.4.153/30" eth2    # link ke Shigeru
    add_ip "192.228.4.149/30" eth3    # link ke Misato
    add_ip "192.228.4.145/30" eth4    # link ke Kaji
    add_ip "192.228.4.133/30" eth5    # link ke Asuka
    add_ip "192.228.4.125/30" eth6    # link ke Hikari
    add_ip "192.228.4.109/30" eth7    # link ke Yui
    add_ip "192.228.4.105/30" eth8    # Switch-Cmd (gateway Cmd)
    # rute downstream (diringkas)
    add_route 192.228.0.0/23   192.228.4.110   # Quarters via Yui
    add_route 192.228.3.0/25   192.228.4.110   # Hangar via Yui
    add_route 192.228.4.0/27   192.228.4.110   # Garden via Yui
    add_route 192.228.4.32/28  192.228.4.110   # Dock via Yui
    add_route 192.228.4.112/29 192.228.4.110   # Yui-Shinji + Yui-Rei (ringkas)
    add_route 192.228.4.120/30 192.228.4.110   # Yui-Mari
    add_route 192.228.2.0/24   192.228.4.126   # Comm via Hikari
    add_route 192.228.3.224/27 192.228.4.126   # Relay via Hikari
    add_route 192.228.4.128/30 192.228.4.126   # Hikari-Kaworu
    add_route 192.228.3.128/26 192.228.4.134   # Bunker via Asuka
    add_route 192.228.4.48/29  192.228.4.134   # Lab via Asuka
    add_route 192.228.4.96/30  192.228.4.134   # Archive via Asuka
    add_route 192.228.4.136/29 192.228.4.134   # Asuka-Kensuke + Asuka-Ritsuko (ringkas)
    add_route 192.228.4.100/30 192.228.4.146   # Intel via Kaji
    add_route 192.228.4.64/29  192.228.4.150   # Cage via Misato
    add_route 192.228.4.80/28  192.228.4.154   # Monolith + Radar via Shigeru (ringkas)
    add_route 192.228.4.156/30 192.228.4.154   # Shigeru-Makoto
    add_route 192.228.4.56/29  192.228.4.162   # Terminal via Fuyutsuki
    add_route 192.228.3.192/27 192.228.4.162   # Medic via Fuyutsuki
    add_route 192.228.4.72/29  192.228.4.162   # Dogma via Fuyutsuki
    add_route 192.228.4.164/30 192.228.4.162   # Fuyutsuki-Maya
    add_route 192.228.4.168/30 192.228.4.162   # Fuyutsuki-Toji
    ;;
  yui)
    add_ip "192.228.4.110/30" eth0   # link ke Gendo
    add_ip "192.228.3.1/25"   eth1   # Switch-Hangar (gateway)
    add_ip "192.228.4.121/30" eth2   # link ke Mari
    add_ip "192.228.4.117/30" eth3   # link ke Rei
    add_ip "192.228.4.113/30" eth4   # link ke Shinji
    add_route default 192.228.4.109
    add_route 192.228.4.0/27  192.228.4.114   # Garden via Shinji
    add_route 192.228.0.0/23  192.228.4.118   # Quarters via Rei
    add_route 192.228.4.32/28 192.228.4.122   # Dock via Mari
    ;;
  shinji)
    add_ip "192.228.4.114/30" eth0   # link ke Yui
    add_ip "192.228.4.1/27"   eth1   # Switch-Garden (gateway)
    add_route default 192.228.4.113
    ;;
  rei)
    add_ip "192.228.4.118/30" eth0   # link ke Yui
    add_ip "192.228.0.1/23"   eth1   # Switch-Quarters (gateway)
    add_route default 192.228.4.117
    ;;
  mari)
    add_ip "192.228.4.122/30" eth0   # link ke Yui
    add_ip "192.228.4.33/28"  eth1   # Switch-Dock (gateway)
    add_route default 192.228.4.121
    ;;
  hikari)
    add_ip "192.228.4.126/30" eth0   # link ke Gendo
    add_ip "192.228.2.1/24"   eth1   # Switch-Comm (gateway)
    add_ip "192.228.4.129/30" eth2   # link ke Kaworu
    add_route default 192.228.4.125
    add_route 192.228.3.224/27 192.228.4.130  # Relay via Kaworu
    ;;
  kaworu|koworu)
    add_ip "192.228.4.130/30" eth0   # link ke Hikari
    add_ip "192.228.3.225/27" eth1   # Switch-Relay (gateway)
    add_route default 192.228.4.129
    ;;
  asuka)
    add_ip "192.228.4.134/30" eth0   # link ke Gendo
    add_ip "192.228.4.137/30" eth1   # link ke Kensuke
    add_ip "192.228.4.141/30" eth2   # link ke Ritsuko
    add_ip "192.228.4.97/30"  eth3   # Switch-Archive (gateway)
    add_route default 192.228.4.133
    add_route 192.228.3.128/26 192.228.4.138  # Bunker via Kensuke
    add_route 192.228.4.48/29  192.228.4.142  # Lab via Ritsuko
    ;;
  kensuke)
    add_ip "192.228.3.129/26" eth0   # Switch-Bunker (gateway)
    add_ip "192.228.4.138/30" eth1   # link ke Asuka
    add_route default 192.228.4.137
    ;;
  ritsuko)
    add_ip "192.228.4.49/29"  eth0   # Switch-Lab (gateway)
    add_ip "192.228.4.142/30" eth1   # link ke Asuka
    add_route default 192.228.4.141
    ;;
  kaji)
    add_ip "192.228.4.146/30" eth0   # link ke Gendo
    add_ip "192.228.4.101/30" eth1   # Switch-Intel (gateway)
    add_route default 192.228.4.145
    ;;
  misato)
    add_ip "192.228.4.150/30" eth0   # link ke Gendo
    add_ip "192.228.4.65/29"  eth1   # Switch-Cage (gateway)
    add_route default 192.228.4.149
    ;;
  shigeru)
    add_ip "192.228.4.154/30" eth0   # link ke Gendo
    add_ip "192.228.4.157/30" eth1   # link ke Makoto
    add_ip "192.228.4.81/29"  eth2   # Switch-Monolith (gateway)
    add_route default 192.228.4.153
    add_route 192.228.4.88/29 192.228.4.158  # Radar via Makoto
    ;;
  makoto)
    add_ip "192.228.4.158/30" eth0   # link ke Shigeru
    add_ip "192.228.4.89/29"  eth1   # Switch-Radar (gateway)
    add_route default 192.228.4.157
    ;;
  fuyutsuki)
    add_ip "192.228.4.162/30" eth0   # link ke Gendo
    add_ip "192.228.4.165/30" eth1   # link ke Maya
    add_ip "192.228.4.169/30" eth2   # link ke Toji
    add_ip "192.228.4.57/29"  eth3   # Switch-Terminal (gateway)
    add_route default 192.228.4.161
    add_route 192.228.3.192/27 192.228.4.166  # Medic via Maya
    add_route 192.228.4.72/29  192.228.4.170  # Dogma via Toji
    ;;
  maya)
    add_ip "192.228.4.166/30" eth0   # link ke Fuyutsuki
    add_ip "192.228.3.193/27" eth1   # Switch-Medic (gateway)
    add_route default 192.228.4.165
    ;;
  toji)
    add_ip "192.228.4.170/30" eth0   # link ke Fuyutsuki
    add_ip "192.228.4.73/29"  eth1   # Switch-Dogma (gateway)
    add_route default 192.228.4.169
    ;;
  *)
    echo "ERROR: hostname '$HOST' tidak dikenali."
    echo "Pastikan node ini adalah salah satu dari 17 router, atau jalankan: sh router.sh <nama>"
    echo "Nama valid: gendo yui shinji rei mari hikari kaworu asuka kensuke ritsuko kaji misato shigeru makoto fuyutsuki maya toji"
    exit 1
    ;;
esac

echo "==> Selesai. Verifikasi: ip -br addr"
ip -br addr
