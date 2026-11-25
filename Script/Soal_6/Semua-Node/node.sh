#!/bin/sh
# ============================================================================
# node.sh — Soal 6: IP statis + gateway PERMANEN untuk SEMUA node non-router.
#
# CARA PAKAI:
#   Copy file INI (sama persis) ke /root SEMUA 25 node non-router, lalu:
#       sh /root/node.sh
#   Script membaca hostname sendiri, lalu memasang IP sesuai VLSM + glosarium
#   (gateway = IP usable pertama; node = usable berikutnya sesuai tabel host).
#
#   - IP dipasang LANGSUNG (runtime) DAN disimpan ke /etc/network/interfaces
#     supaya bertahan setelah node di-stop/start (syarat Soal 6).
#   - DNS: nameserver 8.8.8.8.
#   - Armisael/Lilith/Sachiel/Comm-Net dapat IP yang sama dengan node-uji
#     yang lama -> script ini MENGGANTIKAN node-uji/*-tmp.sh.
#   - Idempoten: aman dijalankan ulang.
#   - Kompatibel debinet (bash) maupun alpinet (busybox ash).
# ============================================================================

HOST="$(echo "${1:-$(hostname)}" | tr 'A-Z' 'a-z')"

setup_node() {
  _ip="$1"; _pfx="$2"; _mask="$3"; _gw="$4"
  # pasang IP langsung (idempoten)
  ip addr show dev eth0 2>/dev/null | grep -q "$_ip/" || ip addr add "$_ip/$_pfx" dev eth0
  # gateway (del dulu lalu add: kompatibel busybox + idempoten)
  ip route del default 2>/dev/null
  ip route add default via "$_gw"
  # DNS
  echo "nameserver 8.8.8.8" > /etc/resolv.conf
  # simpan permanen (bertahan setelah restart)
  cat > /etc/network/interfaces <<EOF
auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address $_ip
    netmask $_mask
    gateway $_gw
EOF
  echo "==> $(hostname): $_ip/$_pfx  gw $_gw  (permanen: /etc/network/interfaces)"
}

case "$HOST" in
  # Switch-Quarters (Rei)      192.228.0.0/23   gw .0.1
  quarters)        setup_node 192.228.0.2   23 255.255.254.0   192.228.0.1 ;;
  # Switch-Comm (Hikari)       192.228.2.0/24   gw .2.1
  comm-net|comn-net) setup_node 192.228.2.2 24 255.255.255.0   192.228.2.1 ;;
  # Switch-Hangar (Yui)        192.228.3.0/25   gw .3.1
  hangar-crew)     setup_node 192.228.3.2   25 255.255.255.128 192.228.3.1 ;;
  # Switch-Bunker (Kensuke)    192.228.3.128/26 gw .3.129
  sachiel)         setup_node 192.228.3.130 26 255.255.255.192 192.228.3.129 ;;
  # Switch-Medic (Maya)        192.228.3.192/27 gw .3.193  (urutan tabel host: 1.Pen-Pen 2.Medic-Bay)
  pen-pen)         setup_node 192.228.3.194 27 255.255.255.224 192.228.3.193 ;;
  medic-bay)       setup_node 192.228.3.195 27 255.255.255.224 192.228.3.193 ;;
  # Switch-Relay (Kaworu)      192.228.3.224/27 gw .3.225
  relay-node)      setup_node 192.228.3.226 27 255.255.255.224 192.228.3.225 ;;
  # Switch-Garden (Shinji)     192.228.4.0/27   gw .4.1
  garden-staff)    setup_node 192.228.4.2   27 255.255.255.224 192.228.4.1 ;;
  # Switch-Dock (Mari)         192.228.4.32/28  gw .4.33
  dock-crew)       setup_node 192.228.4.34  28 255.255.255.240 192.228.4.33 ;;
  # Switch-Lab (Ritsuko)       192.228.4.48/29  gw .4.49  (1.Entry-Plug 2.Dummy-Plug)
  entry-plug)      setup_node 192.228.4.50  29 255.255.255.248 192.228.4.49 ;;
  dummy-plug)      setup_node 192.228.4.51  29 255.255.255.248 192.228.4.49 ;;
  # Switch-Terminal (Fuyutsuki) 192.228.4.56/29 gw .4.57  (1.Casper 2.Balthasar 3.Melchior)
  magi-casper)     setup_node 192.228.4.58  29 255.255.255.248 192.228.4.57 ;;
  magi-balthasar)  setup_node 192.228.4.59  29 255.255.255.248 192.228.4.57 ;;
  magi-melchior)   setup_node 192.228.4.60  29 255.255.255.248 192.228.4.57 ;;
  # Switch-Cage (Misato)       192.228.4.64/29  gw .4.65  (1.Unit-01 2.Unit-02 3.Unit-00)
  unit-01)         setup_node 192.228.4.66  29 255.255.255.248 192.228.4.65 ;;
  unit-02)         setup_node 192.228.4.67  29 255.255.255.248 192.228.4.65 ;;
  unit-00)         setup_node 192.228.4.68  29 255.255.255.248 192.228.4.65 ;;
  # Switch-Dogma (Toji)        192.228.4.72/29  gw .4.73  (1.Lilith 2.Adam)
  lilith)          setup_node 192.228.4.74  29 255.255.255.248 192.228.4.73 ;;
  adam)            setup_node 192.228.4.75  29 255.255.255.248 192.228.4.73 ;;
  # Switch-Monolith (Shigeru)  192.228.4.80/29  gw .4.81  (1.Zeruel 2.Armisael)
  zeruel)          setup_node 192.228.4.82  29 255.255.255.248 192.228.4.81 ;;
  armisael)        setup_node 192.228.4.83  29 255.255.255.248 192.228.4.81 ;;
  # Switch-Radar (Makoto)      192.228.4.88/29  gw .4.89
  radar-array)     setup_node 192.228.4.90  29 255.255.255.248 192.228.4.89 ;;
  # Switch-Archive (Asuka)     192.228.4.96/30  gw .4.97
  archive-vault)   setup_node 192.228.4.98  30 255.255.255.252 192.228.4.97 ;;
  # Switch-Intel (Kaji)        192.228.4.100/30 gw .4.101
  spy)             setup_node 192.228.4.102 30 255.255.255.252 192.228.4.101 ;;
  # Switch-Cmd (Gendo)          192.228.4.104/30 gw .4.105
  tokyo3-core)     setup_node 192.228.4.106 30 255.255.255.252 192.228.4.105 ;;
  *)
    echo "ERROR: hostname '$HOST' bukan node non-router."
    echo "node.sh hanya untuk 25 end-device. (Router pakai router.sh)"
    exit 1
    ;;
esac

echo "--- ip -br addr ---"
ip -br addr
