#!/bin/bash
# ============================================================================
# soal7.sh — SOAL 7: aktifkan MAGI Casper (listener TCP 5000).
#
# DIJALANKAN DI : node **Magi-Casper**
# CARA PAKAI    : nano /root/magi-casper.sh  -> paste isi file ini -> save
#                 sh /root/magi-casper.sh
# Bukti         : pesan diterima tampil di console + /root/terima-5000.log
# ============================================================================

echo "==> [Casper] Install iptables + netcat-traditional..."
apt-get update -y >/dev/null 2>&1
apt-get install -y iptables netcat-traditional >/dev/null 2>&1

# matikan listener lama supaya tidak dobel (idempoten)
command -v pkill >/dev/null 2>&1 && pkill -f "nc -l -p 5000" ; sleep 1

echo "==> [Casper] Listener TCP 5000 AKTIF. Menunggu pesan..."
(while true; do nc -l -p 5000 | tee -a /root/terima-5000.log; done) &
echo "==> [Casper] Selesai. Pesan masuk akan tampil di console ini."
