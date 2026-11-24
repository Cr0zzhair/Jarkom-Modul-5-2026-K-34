#!/bin/bash
# commnet-tmp.sh — IP SEMENTARA node uji Comm-Net (Soal 3, 4, 5)
# Switch-Comm, subnet 192.228.2.0/24, gateway .1, node ke-1 = .2
ip addr show dev eth0 2>/dev/null | grep -q "192.228.2.2" || ip addr add 192.228.2.2/24 dev eth0
ip route replace default via 192.228.2.1
echo "nameserver 8.8.8.8" > /etc/resolv.conf
echo "==> Comm-Net: 192.228.2.2/24 gw .1"
ip -br addr
