#!/bin/bash
# ============================================================================
# listener19.sh — SOAL 19: listener TCP 9000 ( LENGKAP — tanpa ngetik manual ).
# Paste dan jalankan di Armisael, Zeruel, dan Lilith (dua node, script sama):
#   cat > /root/listener19.sh << 'EOF' ... EOF   lalu   sh /root/listener19.sh
# Otomatis: install nc kalau belum ada, bersihkan log lama, nyalakan listener,
# cek port 9000 benar-benar LISTEN. Pesan masuk tampil di console + log.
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
sleep 1
if ss -ltn 2>/dev/null | grep -q ':9000' || netstat -ltn 2>/dev/null | grep -q ':9000'; then
  echo "[OK] port 9000 terkonfirmasi LISTEN — biarkan console ini terbuka"
else
  echo "[PERIKSA] port 9000 belum terlihat LISTEN — jalankan ulang script ini"
fi
echo "==> [$(hostname -s)] Pesan masuk tampil di console ini + /root/terima-9000.log"
