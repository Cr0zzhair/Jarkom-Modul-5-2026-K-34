#!/bin/bash
# ============================================================================
# soal8.sh — SOAL 8: layanan kondisi-normal Pen-Pen (TCP 80).
#
# DIJALANKAN DI : node **Pen-Pen**
# CARA PAKAI    : nano /root/pen-pen.sh -> paste isi file ini -> save
#                 sh /root/pen-pen.sh
# Bukti         : koneksi ke port 80 dijawab "Welcome to {hostname}"
# ============================================================================

echo "==> [Pen-Pen] Install iptables + netcat-traditional..."
apt-get update -y >/dev/null 2>&1
apt-get install -y iptables netcat-traditional >/dev/null 2>&1

# matikan listener lama supaya tidak dobel (idempoten)
command -v pkill >/dev/null 2>&1 && pkill -f "nc -l -p 80" ; sleep 1

echo "==> [Pen-Pen] Listener TCP 80 AKTIF (menjawab: Welcome to $(hostname))"
(while true; do echo "Welcome to $(hostname)" | nc -l -p 80; done) &
echo "==> [Pen-Pen] Selesai."
