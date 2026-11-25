#!/bin/bash
# ============================================================================
# gendo.sh — Soal 4 (NAT) & Soal 5 (Firewall), khusus router Gendo.
#
# SEKALI JALAN — tanpa perintah manual apa pun:
#   [1] Minta IP DHCP untuk eth0 (coba dhclient/udhcpc/busybox/dhcpcd).
#       Kalau tidak ada DHCP client: bootstrap (IP statis sementara ->
#       apt install isc-dhcp-client -> hapus statis -> DHCP asli).
#   [2] Pasang NAT masquerade (tahan ganti IP NAT1, pakai -o interface).
#   [3] Pasang firewall INPUT/FORWARD DROP + izin sesuai soal.
#   [4] Tampilkan semua bukti (iptables, counter NAT, IP eth0).
#
# Idempoten: aman dijalankan ulang kapan saja (setelah reload/reset).
# ============================================================================

INTERNAL="192.228.0.0/21"   # prefix internal kelompok
WAN="eth0"                  # interface ke NAT1
BOOT_IP="192.168.122.100"   # IP statis sementara (subnet default NAT1 GNS3)
BOOT_GW="192.168.122.1"     # gateway NAT1 (subnet default GNS3)

sysctl -w net.ipv4.ip_forward=1 >/dev/null

have_ipv4() {
  ip -4 addr show dev "$1" 2>/dev/null | grep -q "inet "
}

# ================== [1] DHCP eth0 ==================
echo "==> [1] Minta IP DHCP untuk eth0 (NAT1)..."
ip link set eth0 up

if ! have_ipv4 "$WAN"; then
  if command -v dhclient >/dev/null 2>&1; then
    dhclient "$WAN" 2>/dev/null
  elif command -v udhcpc >/dev/null 2>&1; then
    udhcpc -i "$WAN" -q -n 2>/dev/null
  elif command -v busybox >/dev/null 2>&1 && busybox --list 2>/dev/null | grep -q "^udhcpc$"; then
    busybox udhcpc -i "$WAN" -q -n 2>/dev/null
  elif command -v dhcpcd >/dev/null 2>&1; then
    dhcpcd "$WAN" 2>/dev/null
  fi
fi

# Bootstrap: kalau masih belum dapat IP -> install DHCP client lewat statis sementara
if ! have_ipv4 "$WAN"; then
  echo "==> Tidak ada DHCP client / belum dapat IP. Bootstrap dengan IP statis sementara..."
  ip addr add "$BOOT_IP/24" dev "$WAN" 2>/dev/null
  ip route replace default via "$BOOT_GW" 2>/dev/null
  echo "nameserver 8.8.8.8" > /etc/resolv.conf
  apt-get update -y >/dev/null 2>&1
  apt-get install -y isc-dhcp-client >/dev/null 2>&1
  # buang konfigurasi statis sementara
  ip addr del "$BOOT_IP/24" dev "$WAN" 2>/dev/null
  ip route del default via "$BOOT_GW" 2>/dev/null
  # jalankan DHCP asli
  if command -v dhclient >/dev/null 2>&1; then
    dhclient -v "$WAN"
  fi
fi

if have_ipv4 "$WAN"; then
  echo "[PASS] eth0 dapat IP:"
  ip -4 addr show dev "$WAN" | grep "inet "
else
  echo "[FAIL] eth0 MASIH belum dapat IP."
  echo "       Kemungkinan subnet NAT1 bukan 192.168.122.x -> laporkan output ini."
fi

# ================== [2] NAT (soal 4) ==================
add_rule() {
  local table="$1"; local chain="$2"; shift 2
  iptables -t "$table" -C "$chain" "$@" 2>/dev/null || iptables -t "$table" -A "$chain" "$@"
}

# hanya traffic prefix internal yang keluar via NAT1 di-MASQUERADE
# pakai -o interface (bukan IP) supaya tahan ganti IP NAT1
add_rule nat POSTROUTING -s "$INTERNAL" -o "$WAN" -j MASQUERADE

# ================== [3] Firewall (soal 5) ==================
iptables -P INPUT DROP
iptables -P FORWARD DROP

add_rule filter INPUT -i lo -j ACCEPT
add_rule filter INPUT   -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
add_rule filter FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
add_rule filter INPUT -i "$WAN" -p udp --sport 67 --dport 68 -j ACCEPT
add_rule filter FORWARD -s "$INTERNAL" -o "$WAN" -j ACCEPT
add_rule filter FORWARD -s "$INTERNAL" -d "$INTERNAL" -j ACCEPT
add_rule filter INPUT -s "$INTERNAL" -j ACCEPT

# ================== [4] Bukti ==================
echo "==> iptables -S"
iptables -S
echo "==> iptables -t nat -S"
iptables -t nat -S
echo "==> counter NAT"
iptables -t nat -L POSTROUTING -v -n
echo "==> eth0 (NAT1):"
ip -br addr show "$WAN"
