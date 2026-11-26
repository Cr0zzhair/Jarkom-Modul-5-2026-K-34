#!/bin/bash
# ============================================================================
# kirim17.sh — SOAL 17: kirim pesan dari Casper ke IP Zeruel port 9000 —
# lengkap: sekali jalan, semua bukti tercetak otomatis.
#
# DIJALANKAN DI : node **Magi-Casper** (192.228.4.58)
# CARA PAKAI    : sh /root/kirim17.sh
#
# Hasil yang benar setelah ini:
#   - pesan MUNCUL di console/log PEN-PEN (/root/terima-9000.log)
#   - log ZERUEL tetap kosong (saldo bukti: ambil screenshot di dua node itu)
#   - ping Casper->Zeruel tetap berhasil (ping TIDAK dialihkan, rule -p tcp)
# ============================================================================

command -v nc >/dev/null 2>&1 || {
  apt-get update -y >/dev/null 2>&1
  apt-get install -y netcat-traditional >/dev/null 2>&1
}

PESAN="pesan-rahasia-casper-$(date +%s)"
echo "==> [Casper] Mengirim \"$PESAN\" ke 192.228.4.82:9000 (IP Zeruel)..."
echo "$PESAN" | nc -w 3 192.228.4.82 9000 && echo "==> [Casper] Terkirim (koneksi sukses, Casper tak sadar dialihkan)."

echo ""
echo "==> [Casper] Bukti ping TIDAK dialihkan:"
if ping -c2 -W2 192.228.4.82 >/dev/null 2>&1; then
  echo "[OK] ping ke Zeruel berhasil (ICMP tak tersentuh rule TCP)"
else
  echo "[FAIL] ping ke Zeruel gagal — ini TIDAK seharusnya terjadi"
fi

echo ""
echo "==> [Casper] Bukti balasan terlihat dari Zeruel (routing benar):"
ip route get 192.228.4.82 | head -1

echo ""
echo "==> Langkah cek hasil (screenshot):"
echo "    Pen-Pen : cat /root/terima-9000.log  -> pesan HARUS ada"
echo "    Zeruel  : cat /root/terima-9000.log  -> HARUS kosong"
echo "    Fuyutsuki: sh /root/conntrack17.sh   -> entri conntrack (segera!)"
