#!/bin/bash
# lilith-tmp.sh — IP SEMENTARA node uji Lilith (Soal 3, 4, 5)
# Switch-Dogma, subnet 192.228.4.72/29, gateway .73, node ke-1 = .74
ip addr show dev eth0 2>/dev/null | grep -q "192.228.4.74" || ip addr add 192.228.4.74/29 dev eth0
ip route replace default via 192.228.4.73
echo "nameserver 8.8.8.8" > /etc/resolv.conf
echo "==> Lilith: 192.228.4.74/29 gw .73"
ip -br addr
