#!/bin/bash
# ============================================================================
# soal15.sh — SOAL 15: Banjir ping di pusat komando (rate-limit ping masuk).
#
# DIJALANKAN DI : node **Tokyo3-Core** (192.228.4.106, Switch-Cmd)
# CARA PAKAI    : paste blok cat > ... << 'EOF' ini di terminal -> jalan sendiri
#
# ATURAN:
#   - Ping MASUK ke Tokyo3-Core maksimal 5/detik; kelebihannya DIBUANG (DROP).
#   - Tidak mengganggu ping di bawah batas; TIDAK membatasi ping yang
#     DIKIRIM Tokyo3-Core sendiri (rule hanya menyasar echo-request di INPUT,
#     arah datang; balasan ping keluar = echo-reply, tidak dibatasi).
#
# PENTING (fix v2): rule limit ping HARUS di ATAS rule ESTABLISHED, karena
# conntrack menganggap echo-request lanjutan dalam sesi ping sebagai
# ESTABLISHED — kalau ESTABLISHED di atas, semua ping lolos lewat situ dan
# limit tidak pernah dicocokkan. ESTABLISHED dibatasi ke echo-reply saja
# (balasan ping keluar kita), jadi tetap tidak menembus limit.
#
# ROBUST: kalau modul `-m limit` tidak tersedia, fallback ke `-m recent`.
# ============================================================================

LIM=5    # ping per detik

echo "==> [Tokyo3-Core] Firewall SEBELUM (diagnosis):"
iptables -S INPUT

fail() { echo "[GAGAL] $1"; exit 1; }

# --- bangun ulang INPUT dari nol (idempoten; Tokyo3-Core belum punya rule lain) ---
iptables -F INPUT

# 1) PING DULU (sebelum ESTABLISHED!): echo-request di bawah batas -> lolos
if iptables -A INPUT -p icmp --icmp-type echo-request \
     -m limit --limit ${LIM}/sec --limit-burst ${LIM} -j ACCEPT 2>/dev/null \
   && iptables -C INPUT -p icmp --icmp-type echo-request \
     -m limit --limit ${LIM}/sec --limit-burst ${LIM} -j ACCEPT 2>/dev/null; then
  MODE="limit"
  # 2) kelebihan echo-request -> dibuang
  iptables -A INPUT -p icmp --icmp-type echo-request -j DROP \
    || fail "rule DROP tidak terpasang (semua ping akan lolos!)"
else
  echo "==> [PERINGATAN] modul -m limit tidak bisa dipakai; fallback ke -m recent"
  # catat setiap ping masuk, buang yang ke-6 dst dalam 1 detik
  iptables -A INPUT -p icmp --icmp-type echo-request \
       -m recent --name PINGFLOOD --set \
    || fail "rule recent --set tidak terpasang"
  iptables -A INPUT -p icmp --icmp-type echo-request \
       -m recent --name PINGFLOOD --update --seconds 1 --hitcount $((LIM+1)) -j DROP \
    || fail "rule recent --hitcount tidak terpasang"
  MODE="recent"
fi

# 3) balasan koneksi yang sudah ada (termasuk balasan ping KELUAR kita =
#    echo-reply) tetap masuk — di bawah rule ping, jadi tidak menembus limit
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT \
  || fail "rule ESTABLISHED,RELATED tidak terpasang"

echo "==> [Tokyo3-Core] MODE terpasang : $MODE"
echo "==> [Tokyo3-Core] Firewall SETELAH + counter:"
iptables -L INPUT -v -n

# --- self-check akhir ---
# CATATAN: `iptables -S` menormalisasi --icmp-type echo-request -> --icmp-type 8,
# jadi self-check mencocokkan token yang stabil (limit/recent/DROP), bukan teksnya.
# urutan berdasar nomor baris: limit/recent harus di ATAS ESTABLISHED.
N_LIMIT=$(iptables -S INPUT | grep -nE -- '-m (limit|recent)' | head -1 | cut -d: -f1)
N_EST=$(iptables -S INPUT | grep -n 'ESTABLISHED' | head -1 | cut -d: -f1)
[ -n "$N_LIMIT" ] && [ -n "$N_EST" ] && [ "$N_LIMIT" -lt "$N_EST" ] \
  || fail "self-check: rule limit echo-request tidak berada di atas ESTABLISHED"
if [ "$MODE" = "limit" ]; then
  N_DROP=$(iptables -S INPUT | grep -nE -- 'icmp.*-j DROP' | head -1 | cut -d: -f1)
  [ -n "$N_DROP" ] && [ "$N_DROP" -lt "$N_EST" ] \
    || fail "self-check: rule DROP tidak ditemukan / posisinya salah"
else
  iptables -S INPUT | grep -qE 'recent.*DROP' || fail "self-check: rule recent DROP tidak ditemukan"
fi

echo "==> [Tokyo3-Core] Selesai:"
echo "    - ping rapat (mis. dari Lilith: ping -i 0.1 -c50) -> sebagian hilang,"
echo "      counter rule buangan naik (sh /root/counter15.sh)"
echo "    - ping biasa dengan jeda >= 3 detik -> semuanya berhasil"
echo "    - ping KELUAR dari Tokyo3-Core sendiri tidak dibatasi"
echo "==> Bukti: sh /root/verify15.sh  (di Lilith)"
