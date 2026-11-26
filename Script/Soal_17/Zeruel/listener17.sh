#!/bin/bash
# ============================================================================
# listener17.sh — SOAL 17: listener TCP 9000.
# Paste dan jalankan di **Pen-Pen** DAN **Zeruel** (dua node, script sama):
#   sh /root/listener17.sh
# Pesan yang diterima tampil di console + /root/terima-9000.log
# (Pen-Pen: HARUS ada pesan | Zeruel: HARUS kosong).
# ============================================================================

command -v nc >/dev/null 2>&1 || {
  apt-get update -y >/dev/null 2>&1
  apt-get install -y netcat-traditional >/dev/null 2>&1
}

# matikan listener lama supaya tidak dobel (idempoten)
command -v pkill >/dev/null 2>&1 && pkill -f "nc -l -p 9000"
sleep 1

echo "==> [$(hostname -s)] Listener TCP 9000 AKTIF. Menunggu pesan..."
(while true; do nc -l -p 9000 | tee -a /root/terima-9000.log; done) &
echo "==> [$(hostname -s)] Selesai. Pesan masuk tampil di console + /root/terima-9000.log"
