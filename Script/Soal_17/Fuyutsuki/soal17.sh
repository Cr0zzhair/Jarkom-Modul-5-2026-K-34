#!/bin/bash
# ============================================================================
# soal17.sh — SOAL 17: SIHIR HITAM (DNAT di Fuyutsuki) — sekali jalan & lengkap.
#
# DIJALANKAN DI : node **Fuyutsuki** (gateway Switch-Terminal)
# CARA PAKAI    : paste blok cat > ... << 'EOF' di terminal -> jalan sendiri
#
# Yang dilakukan script ini AUTOMATIS:
#   [1] perbaiki /etc/resolv.conf kalau kosong (penyebab apt menggantung)
#   [2] pasang rule DNAT: TCP Casper(.58)->Zeruel(.82)  =>  Pen-Pen(.194)
#       (rule hanya -p tcp -> ping TIDAK dialihkan; conntrack menulis-ulang
#        balasan jadi "dari Zeruel" otomatis)
#   [3] pasang conntrack tool (best-effort, fallback /proc tanpa apt)
#   [4] verifikasi: rule terpasang + penjelasan langkah demo berikutnya
# Idempoten: aman dijalankan ulang kapan saja.
# ============================================================================

CASPER=192.228.4.58
ZERUEL=192.228.4.82
PENPEN=192.228.3.194

fail() { echo "[GAGAL] $1"; exit 1; }

# ---------- [1] DNS ----------
echo "==> [1/4] Perbaiki /etc/resolv.conf (kalau kosong)..."
if ! grep -q "nameserver" /etc/resolv.conf 2>/dev/null; then
  echo "nameserver 8.8.8.8" > /etc/resolv.conf
  echo "    -> diperbaiki: nameserver 8.8.8.8"
else
  echo "    -> sudah ada nameserver (lewati)"
fi

# ---------- [2] DNAT ----------
echo "==> [2/4] Pasang rule DNAT (TCP Casper->Zeruel => Pen-Pen)..."
sysctl -w net.ipv4.ip_forward=1 >/dev/null
iptables -t nat -C PREROUTING -s "$CASPER" -d "$ZERUEL" -p tcp \
    -j DNAT --to-destination "$PENPEN" 2>/dev/null \
  || iptables -t nat -A PREROUTING -s "$CASPER" -d "$ZERUEL" -p tcp \
    -j DNAT --to-destination "$PENPEN" \
  || fail "rule DNAT tidak terpasang"
iptables -t nat -S PREROUTING | grep -q "DNAT" \
  || fail "self-check: rule DNAT tidak ditemukan"
iptables -t nat -S PREROUTING | grep DNAT

# ---------- [3] conntrack tool (best-effort) ----------
echo "==> [3/4] Siapkan pembacaan conntrack..."
if command -v conntrack >/dev/null 2>&1; then
  echo "    -> conntrack tool sudah ada"
else
  timeout 45 apt-get install -y -o Acquire::http::Timeout=8 conntrack >/dev/null 2>&1 \
    && command -v conntrack >/dev/null 2>&1 \
    && echo "    -> conntrack tool terpasang" \
    || echo "    -> apt gagal/lama: nanti pakai /proc/net/nf_conntrack (hasil sama)"
fi
# file baca conntrack: tool resmi kalau ada, kalau tidak procfs
cat > /root/conntrack17.sh << 'EOF'
#!/bin/bash
echo "==> [Fuyutsuki] Entri conntrack Casper->Zeruel (dialihkan ke Pen-Pen):"
L=$(conntrack -L 2>/dev/null | grep -E "src=192.228.4.58 .*dst=192.228.4.82")
[ -z "$L" ] && L=$(grep -E "192\.228\.4\.58 .*192\.228\.4\.82" /proc/net/nf_conntrack 2>/dev/null)
[ -z "$L" ] && L=$(grep -E "192\.228\.4\.58 .*192\.228\.4\.82" /proc/net/ip_conntrack 2>/dev/null)
if [ -n "$L" ]; then
  echo "$L" | head -3
  echo ""
  echo "Bukti: orig  = Casper .58 -> Zeruel .82 (yang dilakukan Casper)"
  echo "       reply = Pen-Pen .194 -> Casper .58 (conntrack menulis-ulang"
  echo "       sumber balasan jadi Zeruel .82 => Casper tidak sadar)"
else
  echo "(kosong — jalankan sh /root/kirim17.sh di Casper, lalu cek SEGERA:"
  echo " entri hanya ada selama/sesaat setelah koneksi, timeout pendek)"
fi
echo ""
echo "==> Counter rule DNAT (perhatikan pkts):"
iptables -t nat -L PREROUTING -v -n
EOF
chmod +x /root/conntrack17.sh
echo "    -> /root/conntrack17.sh siap"

# ---------- [4] verifikasi + instruksi ----------
echo "==> [4/4] Status akhir:"
iptables -t nat -L PREROUTING -v -n | grep DNAT
ping -c1 -W2 192.228.3.194 >/dev/null 2>&1 && echo "[OK] jalur ke Pen-Pen (.194) jalan" \
  || echo "[PERIKSA] ping ke Pen-Pen gagal (routing ke Medic?)"

echo ""
echo "===== FUYUTSUKI SIAP. Langkah demo berikutnya (tanpa ngetik manual): ====="
echo "  1) Pen-Pen  : sh /root/listener17.sh   (listener 9000)"
echo "  2) Zeruel   : sh /root/listener17.sh   (listener 9000)"
echo "  3) Casper   : sh /root/kirim17.sh      (kirim pesan ke IP Zeruel:9000)"
echo "     -> console Pen-Pen: pesan MUNCUL | console Zeruel: kosong"
echo "     -> ping Casper->Zeruel tetap berhasil (dicetak otomatis)"
echo "  4) Fuyutsuki: sh /root/conntrack17.sh  -> screenshot entri conntrack"
echo "     (jalankan SEGERA setelah kirim — entri berumur pendek)"
