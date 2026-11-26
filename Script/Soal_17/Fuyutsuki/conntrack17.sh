#!/bin/bash
# ============================================================================
# conntrack17.sh — SOAL 17: tunjukkan tabel conntrack di Fuyutsuki.
# Jalankan di **Fuyutsuki** SETELAH Casper mengirim pesan (sh /root/kirim17.sh):
#   sh /root/conntrack17.sh
# Yang dicari: satu entri tcp dengan pasangan
#   orig : src=192.228.4.58 (Casper) dst=192.228.4.82 (Zeruel) dport=9000
#   reply: src=192.228.3.194 (Pen-Pen) dst=192.228.4.58 -> balasan "dari Zeruel"
# ============================================================================

echo "==> [Fuyutsuki] Entri conntrack Casper->Zeruel (dialihkan ke Pen-Pen):"
FOUND=0
if command -v conntrack >/dev/null 2>&1; then
  OUT=$(conntrack -L 2>/dev/null | grep -E "src=192.228.4.58|dst=192.228.3.194")
  [ -n "$OUT" ] && { echo "$OUT"; FOUND=1; }
else
  OUT=$(cat /proc/net/nf_conntrack 2>/dev/null | grep -E "192.228.4.58|192.228.3.194")
  [ -n "$OUT" ] && { echo "$OUT"; FOUND=1; }
  OUT=$(cat /proc/net/ip_conntrack 2>/dev/null | grep -E "192.228.4.58|192.228.3.194")
  [ -n "$OUT" ] && { echo "$OUT"; FOUND=1; }
fi

if [ "$FOUND" = "0" ]; then
  echo "    (kosong — belum ada koneksi TCP Casper->Zeruel aktif;"
  echo "     jalankan dulu sh /root/kirim17.sh di Casper, ulangi segera"
  echo "     karena entri menghilang setelah koneksi berakhir + timeout)"
fi

echo ""
echo "==> Counter rule DNAT (perhatikan pkts):"
iptables -t nat -L PREROUTING -v -n
