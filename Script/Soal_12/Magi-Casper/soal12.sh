#!/bin/bash
# ============================================================================
# soal12.sh — SOAL 12: perbaiki firewall Casper TANPA membatalkan hardening
#            (dijalankan SETELAH asisten menjalankan break_fw.sh).
#
# DIJALANKAN DI : node **Magi-Casper**
# CARA PAKAI    : nano /root/soal12.sh -> paste -> sh /root/soal12.sh
#
# ANALISIS GEJALA (untuk laporan):
#   - Casper tidak bisa ping 8.8.8.8 / apt-get update → Casper bisa MENGIRIM,
#     tapi BALASAN ditelan policy INPUT DROP (rule ESTABLISHED,RELATED hilang).
#   - Unit-00 tidak bisa TCP 5000 → izin akses listener hilang.
#   - Ping ke Casper tetap ditolak → itu memang benar (Soal 11 dipertahankan).
# PERBAIKAN (hardening tetap): policy INPUT DROP dipertahankan, ping masuk
# tetap ditolak, hanya ditambah: loopback, ESTABLISHED,RELATED, dan izin
# TCP 5000 dari prefix internal.
# ============================================================================

INTERNAL="192.228.0.0/21"

echo "==> [Casper] Firewall SEBELUM perbaikan (diagnosis):"
iptables -S INPUT

echo "==> [Casper] Bangun ulang INPUT yang benar (hardening tetap)..."
iptables -F INPUT
iptables -P INPUT DROP
iptables -A INPUT -i lo -j ACCEPT
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A INPUT -p icmp --icmp-type echo-request -j DROP
iptables -A INPUT -s "$INTERNAL" -p tcp --dport 5000 -j ACCEPT

echo "==> [Casper] Firewall SETELAH perbaikan:"
iptables -S INPUT

echo "==> [Casper] Selesai:"
echo "    - policy INPUT tetap DROP (hardening tidak dibatalkan)"
echo "    - ping masuk tetap ditolak (Soal 11 dipertahankan)"
echo "    - balasan koneksi keluar kembali masuk (ping/apt jalan lagi)"
echo "    - TCP 5000 dari internal diizinkan (Unit-00 bisa nyambung)"
echo "==> Bukti: Magi-Casper/verify12.sh + Unit-00/verify12.sh"
