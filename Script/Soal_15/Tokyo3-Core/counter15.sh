#!/bin/bash
# ============================================================================
# counter15.sh — SOAL 15: tampilkan counter rule ping di Tokyo3-Core.
# Jalankan di **Tokyo3-Core** SEBELUM dan SESUDAH ping rapat dari Lilith:
#   sh /root/counter15.sh
# Counter baris DROP (icmp echo-request) harus NAIK setelah ping rapat,
# kira-kira sebanyak paket yang hilang di ping rapat.
# ============================================================================

echo "==> Counter INPUT (perhatikan pkts pada baris DROP / echo-request):"
iptables -L INPUT -v -n
echo ""
echo "==> Membaca langsung dari /proc (counter mentah, nilai byte+pkts):"
for i in 1 2 3; do
  L=$(iptables-save -c 2>/dev/null | grep -E '^-A INPUT -p icmp' | sed -n "${i}p")
  echo "    rule#$i: $L"
done
echo ""
echo "Bandingkan angka pkts baris DROP sekarang vs sebelum ping rapat dari Lilith."
