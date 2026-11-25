#!/bin/bash
# ============================================================================
# soal8.sh — SOAL 8: kondisi-normal Tokyo3-Core (TCP 80 + 8080).
#
# DIJALANKAN DI : node **Tokyo3-Core**
# CARA PAKAI    : nano /root/tokyo3-core.sh -> paste isi file ini -> save
#                 sh /root/tokyo3-core.sh
# Bukti         : port 80 dijawab "Welcome to {hostname}",
#                 port 8080 dijawab "syifa imutz"
# ============================================================================

echo "==> [Tokyo3-Core] Install iptables + netcat-traditional..."
apt-get update -y >/dev/null 2>&1
apt-get install -y iptables netcat-traditional >/dev/null 2>&1

# matikan listener lama supaya tidak dobel (idempoten)
command -v pkill >/dev/null 2>&1 && pkill -f "nc -l -p 80;" ; sleep 1
command -v pkill >/dev/null 2>&1 && pkill -f "nc -l -p 8080;" ; sleep 1

echo "==> [Tokyo3-Core] Listener TCP 80 (Welcome) + 8080 (syifa imutz) AKTIF..."
(while true; do echo "Welcome to $(hostname)" | nc -l -p 80; done) &
(while true; do echo "syifa imutz" | nc -l -p 8080; done) &
echo "==> [Tokyo3-Core] Selesai."
