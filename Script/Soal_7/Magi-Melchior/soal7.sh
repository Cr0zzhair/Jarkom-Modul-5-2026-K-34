#!/bin/bash
# ============================================================================
# soal7.sh — SOAL 7: aktifkan MAGI Melchior (listener TCP 5000).
#
# DIJALANKAN DI : node **Magi-Melchior**
# CARA PAKAI    : nano /root/magi-melchior.sh -> paste isi file ini -> save
#                 sh /root/magi-melchior.sh
# Bukti         : pesan diterima tampil di console + /root/terima-5000.log
# ============================================================================

echo "==> [Melchior] Install iptables + netcat-traditional..."
apt-get update -y >/dev/null 2>&1
apt-get install -y iptables netcat-traditional >/dev/null 2>&1

# matikan listener lama supaya tidak dobel (idempoten)
command -v pkill >/dev/null 2>&1 && pkill -f "nc -l -p 5000" ; sleep 1

echo "==> [Melchior] Listener TCP 5000 AKTIF. Menunggu pesan..."
(while true; do nc -l -p 5000 | tee -a /root/terima-5000.log; done) &
echo "==> [Melchior] Selesai. Pesan masuk akan tampil di console ini."
