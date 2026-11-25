#!/bin/bash
# ============================================================================
# soal7.sh — SOAL 7: aktifkan MAGI Balthasar (5000 + 5001).
#
# DIJALANKAN DI : node **Magi-Balthasar**
# CARA PAKAI    : nano /root/magi-balthasar.sh -> paste isi file ini -> save
#                 sh /root/magi-balthasar.sh
# Bukti         : pesan tampil di console + /root/terima-5000.log & 5001
# ============================================================================

echo "==> [Balthasar] Install iptables + netcat-traditional..."
apt-get update -y >/dev/null 2>&1
apt-get install -y iptables netcat-traditional >/dev/null 2>&1

# matikan listener lama supaya tidak dobel (idempoten)
command -v pkill >/dev/null 2>&1 && pkill -f "nc -l -p 5000" ; sleep 1
command -v pkill >/dev/null 2>&1 && pkill -f "nc -l -p 5001" ; sleep 1

echo "==> [Balthasar] Listener TCP 5000 dan 5001 AKTIF. Menunggu pesan..."
(while true; do nc -l -p 5000 | tee -a /root/terima-5000.log; done) &
(while true; do nc -l -p 5001 | tee -a /root/terima-5001.log; done) &
echo "==> [Balthasar] Selesai. Pesan masuk akan tampil di console ini."
