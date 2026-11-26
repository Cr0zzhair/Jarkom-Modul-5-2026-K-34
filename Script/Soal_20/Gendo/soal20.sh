#!/bin/bash
# ============================================================================
# soal20.sh — SOAL 20: Uji kebakaran (backup/destroy/restore x2) — GENDO.
#
# DIJALANKAN DI : node **Gendo** (router pusat — punya rute + NAT + firewall)
# CARA PAKAI    : paste blok cat > ... << 'EOF' di terminal -> jalan sendiri
#
# Pola soal (dilakukan DUA kali berturut-turut, hasil harus identik):
#   simpan  : iptables-save  -> /root/gendo.rules
#             ip route save  -> /root/gendo.routes
#   hancur  : hapus semua rule iptables (filter+nat+mangle+raw)
#             hapus rute yang kita tambahkan sendiri
#   pulih   : iptables-restore < /root/gendo.rules
#             rute dipulihkan lewat /root/gendo-rute.sh (SELALU dibuat ulang,
#             22 rute soal 2) — BUKAN /root/gendo.sh milik soal 4-5 (NAT+firewall); isinya = semua rute statis Gendo dari soal 2)
#   cek     : jumlah baris iptables -S & -t nat -S sama sebelum/sesudah,
#             rute kembali, fungsi jalan (ping ke bawah + NAT counter).
# Idempoten: aman dijalankan ulang.
# ============================================================================

NAME=gendo
RULES=/root/$NAME.rules
ROUTES=/root/$NAME.routes
RUTES=/root/gendo-rute.sh

fail() { echo "[GAGAL] $1"; exit 1; }

# ---------- helper: jumlah baris rule ----------
n_rule()    { iptables -S | wc -l; }
n_rule_nat(){ iptables -t nat -S | wc -l; }
snapshot()  { echo "filter=$(n_rule) nat=$(n_rule_nat)"; }

# ---------- SIMPAN ----------
# pengaman: jangan menimpa backup LAMA dengan backup KOSONG (mis. script
# dijalankan ulang saat rule masih kosong karena kegagalan sebelumnya)
if [ -s "$RULES" ] && ! grep -q "^-A " "$RULES"; then
  echo "[PERINGATAN] $RULES lama tampak kosong — dihapus, dibuat backup baru"
  rm -f "$RULES"
fi
echo "==> [SIMPAN] iptables-save -> $RULES, ip route save -> $ROUTES"
iptables-save > "$RULES"   || fail "gagal iptables-save"
ip route save > "$ROUTES"  || fail "gagal simpan rute"
if ! grep -q "^-A " "$RULES"; then
  fail "backup hasilnya kosong (tidak ada rule) — rule harus dipasang dulu (gendo.sh soal 4_5) sebelum uji kebakaran"
fi
BEFORE=$(snapshot)
echo "    kondisi awal: $BEFORE"

# ---------- /root/gendo-rute.sh (pulih rute) ----------
# SELALU dibuat ulang (sumber kebenaran 22 rute statis soal 2).
# TIDAK menyentuh /root/gendo.sh milik soal 4-5 (NAT+firewall teman).
cat > "$RUTES" << 'EOFX'
#!/bin/bash
# gendo-rute.sh — pulihkan rute statis Gendo (soal 2) — idempoten
add() { ip route replace "$@"; }
add 192.228.0.0/23   via 192.228.4.110   # Quarters via Yui
add 192.228.3.0/25   via 192.228.4.110   # Hangar via Yui
add 192.228.4.0/27   via 192.228.4.110   # Garden via Yui
add 192.228.4.32/28  via 192.228.4.110   # Dock via Yui
add 192.228.4.112/29 via 192.228.4.110   # ringkas Yui-Shinji+Yui-Rei
add 192.228.4.120/30 via 192.228.4.110   # Yui-Mari
add 192.228.2.0/24   via 192.228.4.126   # Comm via Hikari
add 192.228.3.224/27 via 192.228.4.126   # Relay via Hikari
add 192.228.4.128/30 via 192.228.4.126   # Hikari-Kaworu
add 192.228.3.128/26 via 192.228.4.134   # Bunker via Asuka
add 192.228.4.48/29  via 192.228.4.134   # Lab via Asuka
add 192.228.4.96/30  via 192.228.4.134   # Archive via Asuka
add 192.228.4.136/29 via 192.228.4.134   # ringkas Asuka-Kensuke+Ritsuko
add 192.228.4.100/30 via 192.228.4.146   # Intel via Kaji
add 192.228.4.64/29  via 192.228.4.150   # Cage via Misato
add 192.228.4.80/28  via 192.228.4.154   # ringkas Monolith+Radar via Shigeru
add 192.228.4.156/30 via 192.228.4.154   # Shigeru-Makoto
add 192.228.4.56/29  via 192.228.4.162   # Terminal via Fuyutsuki
add 192.228.3.192/27 via 192.228.4.162   # Medic via Fuyutsuki
add 192.228.4.72/29  via 192.228.4.162   # Dogma via Toji
add 192.228.4.164/30 via 192.228.4.162   # Fuyutsuki-Maya
add 192.228.4.168/30 via 192.228.4.162   # Fuyutsuki-Toji
echo "    rute Gendo dipulihkan (gendo-rute.sh)"
EOFX
chmod +x "$RUTES"
echo "==> $RUTES siap (22 rute statis soal 2)"

# ---------- fungsi hancur & pulih ----------
hancur() {
  echo "    >> hancur: flush filter+nat+mangle+raw, policy ACCEPT, hapus rute kita"
  for t in filter nat mangle raw; do iptables -t $t -F 2>/dev/null; iptables -t $t -X 2>/dev/null; done
  iptables -P INPUT ACCEPT; iptables -P FORWARD ACCEPT; iptables -P OUTPUT ACCEPT
  # hapus rute statis yang kita tambahkan (bukan connected/kernel & bukan default DHCP)
  ip route show | grep -vE "proto kernel|scope link|default" | cut -d' ' -f1 | while read -r r; do
    ip route del "$r" 2>/dev/null
  done
}

pulih() {
  echo "    >> pulih: iptables-restore + bash /root/gendo-rute.sh"
  iptables-restore < "$RULES" || fail "iptables-restore gagal"
  bash "$RUTES" >/dev/null || fail "pulih rute gagal"
}

cek_fungsi() {
  echo "    >> cek fungsi:"
  ping -c2 -W2 192.228.4.110 >/dev/null 2>&1 && echo "       [OK] ping Yui (downstream)" || echo "       [FAIL] ping Yui"
  ip route | grep -q "192.228.4.80/28" && echo "       [OK] rute ringkas 4.80/28 ada" || echo "       [FAIL] rute ringkas hilang"
}

# ---------- SIKLUS 1 ----------
echo ""
echo "================ SIKLUS 1 ================"
hancur
MID=$(snapshot)
echo "    setelah hancur: $MID"
pulih
AFTER1=$(snapshot)
echo "    setelah pulih : $AFTER1"
cek_fungsi

# ---------- SIKLUS 2 ----------
echo ""
echo "================ SIKLUS 2 ================"
hancur
pulih
AFTER2=$(snapshot)
echo "    setelah pulih : $AFTER2"
cek_fungsi

# ---------- BUKTI ----------
echo ""
echo "================ BUKTI JUMLAH BARIS ================"
echo "    awal       : $BEFORE"
echo "    pulih ke-1 : $AFTER1"
echo "    pulih ke-2 : $AFTER2"
if [ "$BEFORE" = "$AFTER1" ] && [ "$AFTER1" = "$AFTER2" ]; then
  echo "    [PASS] jumlah baris iptables -S & -t nat -S SAMA di ketiganya (tidak dobel)"
else
  echo "    [FAIL] jumlah baris BERBEDA — periksa rule yang ikut terhapus/tambahan"
fi

echo ""
echo "==> counter NAT (harus hidup kembali):"
iptables -t nat -L POSTROUTING -v -n | head -4
echo "==> Selesai — Gendo siap dibuktikan fungsi penuhnya (ping internet dari LAN)."
