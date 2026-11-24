#!/bin/bash
# armisael-tmp.sh — IP SEMENTARA node uji Armisael (Soal 3, 4, 5)
# Dipakai untuk bukti koneksi sebelum IP permanen di Soal 6.
# Switch-Monolith, subnet 192.228.4.80/29, gateway .81, node ke-2 = .83
ip addr show dev eth0 2>/dev/null | grep -q "192.228.4.83" || ip addr add 192.228.4.83/29 dev eth0
ip route replace default via 192.228.4.81
echo "nameserver 8.8.8.8" > /etc/resolv.conf
echo "==> Armisael: 192.228.4.83/29 gw .81"
ip -br addr
