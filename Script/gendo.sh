#!/bin/bash
# ============================================================================
# gendo.sh — Soal 4 (NAT) & Soal 5 (Firewall), KHUSUS router Gendo
#
# CARA PAKAI:
#   Jalankan DI GENDO setelah router.sh (IP + routing sudah terpasang).
#       sh /root/gendo.sh
#
# Semua perintah idempoten (aman dijalankan ulang, tidak dobel rule).
# ============================================================================

INTERNAL="192.228.0.0/21"   # prefix internal kelompok (ubah jika beda)
WAN="eth0"                  # interface ke NAT1 (DHCP)

# --- aktifkan IP forwarding (idempoten) ---
sysctl -w net.ipv4.ip_forward=1 >/dev/null

# --- helper iptables idempoten (cek dulu, baru tambah) ---
add_rule() {
  local table="$1"; local chain="$2"; shift 2
  iptables -t "$table" -C "$chain" "$@" 2>/dev/null || iptables -t "$table" -A "$chain" "$@"
}

# ===================== SOAL 4 : NAT =====================
# Hanya traffic prefix internal yang keluar via NAT1 yang di-MASQUERADE.
# Pakai -o <interface> (bukan IP) supaya TIDAK perlu diubah saat IP NAT1 berganti.
add_rule nat POSTROUTING -s "$INTERNAL" -o "$WAN" -j MASQUERADE

# ===================== SOAL 5 : Firewall =====================
# Policy default DROP, izinkan yang diizinkan.
iptables -P INPUT DROP
iptables -P FORWARD DROP

# Loopback
add_rule filter INPUT -i lo -j ACCEPT

# (a) balasan koneksi yang sudah ada
add_rule filter INPUT   -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
add_rule filter FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

# DHCP dari NAT1 (balasan server: sport 67 -> dport 68)
add_rule filter INPUT -i "$WAN" -p udp --sport 67 --dport 68 -j ACCEPT

# (b) traffic dari jaringan internal ke internet
add_rule filter FORWARD -s "$INTERNAL" -o "$WAN" -j ACCEPT

# (c) traffic antar-LAN (internal -> internal)
add_rule filter FORWARD -s "$INTERNAL" -d "$INTERNAL" -j ACCEPT

# (d) traffic dari jaringan internal ke Gendo sendiri
add_rule filter INPUT -s "$INTERNAL" -j ACCEPT

# Koneksi baru dari sisi NAT1 TIDAK diizinkan (default DROP menanganinya).

echo "==> Selesai. Verifikasi:"
echo "    iptables -S"
iptables -S
echo "    iptables -t nat -S"
iptables -t nat -S
echo "    counter NAT (iptables -t nat -L POSTROUTING -v -n)"
iptables -t nat -L POSTROUTING -v -n
