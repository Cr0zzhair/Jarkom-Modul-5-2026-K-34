#!/bin/bash
# sachiel-tmp.sh — IP SEMENTARA node uji Sachiel (Soal 3, 4, 5)
# Switch-Bunker, subnet 192.228.3.128/26, gateway .129, node ke-1 = .130
ip addr show dev eth0 2>/dev/null | grep -q "192.228.3.130" || ip addr add 192.228.3.130/26 dev eth0
ip route replace default via 192.228.3.129
echo "nameserver 8.8.8.8" > /etc/resolv.conf
echo "==> Sachiel: 192.228.3.130/26 gw .129"
ip -br addr
