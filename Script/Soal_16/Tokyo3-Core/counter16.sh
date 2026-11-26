#!/bin/bash
# ============================================================================
# counter16.sh — SOAL 16: tampilkan counter rule SCAN-NERV di Tokyo3-Core.
# Jalankan di **Tokyo3-Core** SEBELUM dan SESUDAH Dummy-Plug mengetuk port:
#   sh /root/counter16.sh
# Counter (pkts) tiap rule SCAN-NERV: harus naik untuk tiap ketukan 22/23/3306.
# Kalau kernel log terlihat di container, dmesg juga menampilkan barisnya.
# ============================================================================

echo "==> Counter rule SCAN-NERV (iptables -L INPUT -v -n):"
iptables -L INPUT -v -n | grep -E "SCAN-NERV|dpt:(22|23|3306)"

echo ""
echo "==> Baris rule (iptables -S):"
iptables -S INPUT | grep -E "SCAN-NERV|--dport (22|23|3306)"

echo ""
echo "==> Coba baca kernel log (sering kosong di container — bukan masalah):"
dmesg 2>/dev/null | grep "SCAN-NERV" | tail -5
tail -n 5 /var/log/kern.log 2>/dev/null | grep "SCAN-NERV"

echo ""
echo "Bukti utama = counter pkts di atas: naik tiap Dummy-Plug mengetuk port."
