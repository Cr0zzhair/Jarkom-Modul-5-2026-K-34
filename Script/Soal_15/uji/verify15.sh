#!/bin/sh
# ============================================================================
# verify15.sh — Verifikasi Soal 15 (rate-limit ping Tokyo3-Core).
# Jalankan di **Lilith** (192.228.4.74):  sh verify15.sh
#   [1] ping rapat: ping -i 0.1 -c50  -> HARUS sebagian hilang (dibatasi 5/dtk)
#   [2] ping biasa: 3x ping dengan jeda >= 3 detik -> HARUS semuanya berhasil
# Lalu buka Tokyo3-Core dan jalankan 'sh /root/counter15.sh':
# counter baris DROP harus naik ~ (50 - terima) dari langkah [1].
# ============================================================================

PP=192.228.4.106   # Tokyo3-Core
PASS=0; FAIL=0

echo "==> Verifikasi Soal 15 dari $(hostname -s) ke Tokyo3-Core $PP"

# ---------- [1] ping rapat ----------
echo ""
echo "==> [1] Ping rapat: ping -i 0.1 -c50 -W2 $PP"
OUT=$(ping -i 0.1 -c50 -W2 "$PP" 2>&1)
RX=$(printf '%s\n' "$OUT" | grep -c "icmp_seq")
TX=50
LOST=$((TX - RX))
echo "    kirim=$TX terima=$RX hilang=$LOST"
if [ "$RX" -gt 0 ] && [ "$RX" -lt "$TX" ]; then
  echo "[PASS] ping rapat SEBAGIAN hilang -> rate limit bekerja"
  PASS=$((PASS+1))
elif [ "$RX" -eq "$TX" ]; then
  echo "[FAIL] semua paket lolos ($TX/$TX) -> limit TIDAK bekerja"
  FAIL=$((FAIL+1))
else
  echo "[FAIL] semua hilang -> koneksi ke Tokyo3-Core mati total"
  FAIL=$((FAIL+1))
fi

# beri jeda agar bucket limit terisi penuh lagi sebelum tes normal
echo "    menunggu 5 detik (reset bucket limit)..."
sleep 5

# ---------- [2] ping biasa, jeda >= 3 detik ----------
echo ""
echo "==> [2] Ping biasa (3 kali, jeda 3 detik):"
OK=0
i=1
while [ $i -le 3 ]; do
  if ping -c1 -W2 "$PP" >/dev/null 2>&1; then
    echo "    ping#$i -> berhasil"; OK=$((OK+1))
  else
    echo "    ping#$i -> GAGAL (harusnya lolos: di bawah batas)"
  fi
  if [ $i -lt 3 ]; then sleep 3; fi
  i=$((i+1))
done
if [ "$OK" -eq 3 ]; then
  echo "[PASS] ping biasa semua berhasil ($OK/3) -> traffic normal tak terganggu"
  PASS=$((PASS+1))
else
  echo "[FAIL] ping biasa hanya $OK/3 berhasil"
  FAIL=$((FAIL+1))
fi

# ---------- [3] petunjuk bukti counter ----------
echo ""
echo "==> [3] Bukti counter di Tokyo3-Core:"
echo "    jalankan: sh /root/counter15.sh"
echo "    counter baris DROP (echo-request) harus naik ~$LOST dibanding sebelum flood."

echo ""
if [ "$FAIL" = "0" ]; then echo "=> Soal 15 (dari Lilith): SEMUA PASS ($PASS cek)"; else echo "=> Soal 15: ADA $FAIL FAIL"; fi
