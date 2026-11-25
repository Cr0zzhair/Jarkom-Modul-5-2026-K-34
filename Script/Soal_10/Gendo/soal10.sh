#!/bin/bash
# ============================================================================
# soal10.sh — SOAL 10 (bagian GENDO): pulihkan rule NAT yang benar di Gendo
#            (setelah asisten menjalankan break_nat.sh di Gendo).
#
# DIJALANKAN DI : node **Gendo**
# CARA PAKAI    : sh /root/soal10.sh  (idempoten)
#
# NAT YANG BENAR (Soal 4): hanya trafic prefix internal (192.228.0.0/21)
# yang keluar lewat eth0 yang di-MASQUERADE. Router yang menerjemahkan
# alamat sumber seluruh jaringan = GENDO.
# ============================================================================

INTERNAL="192.228.0.0/21"
WAN="eth0"

echo "==> [Gendo] Tabel nat SEBELUM perbaikan (diagnosis):"
iptables -t nat -S

echo "==> [Gendo] Bersihkan POSTROUTING lalu pasang ulang rule yang benar..."
iptables -t nat -F POSTROUTING
iptables -t nat -A POSTROUTING -s "$INTERNAL" -o "$WAN" -j MASQUERADE

echo "==> [Gendo] Tabel nat SETELAH perbaikan:"
iptables -t nat -S

echo "==> [Gendo] Counter NAT:"
iptables -t nat -L POSTROUTING -v -n

echo "==> Lanjut: jalankan Unit-01/verify10.sh di Unit-01 (ping 8.8.8.8)."
echo "==> Jawaban laporan: alamat sumber diterjemahkan di GENDO (MASQUERADE -o eth0)."
