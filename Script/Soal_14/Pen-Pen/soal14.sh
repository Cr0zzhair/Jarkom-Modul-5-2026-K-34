#!/bin/bash
# ============================================================================
# soal14.sh — SOAL 14: Jam kunjungan sang pinguin (time-based firewall).
#
# DIJALANKAN DI : node **Pen-Pen** (192.228.3.194, Switch-Medic)
# CARA PAKAI    : nano /root/soal14.sh -> paste -> sh /root/soal14.sh
#
# ATURAN (ping & TCP 80 ke Pen-Pen, dari mana pun asalnya):
#   - Pilot    : 08.00-16.00 WIB, HANYA Senin-Jumat
#   - Staf     : Lilith, Adam -> 17.00-23.00 WIB, SETIAP hari
#   - Dummy    : Entry-Plug, Dummy-Plug, Spy -> SELALU ditolak
#   - Lainnya  : bebas (tidak ada rule buat mereka; policy tetap ACCEPT)
#
# JAM: iptables -m time membaca jam UTC (7 jam lebih lambat dari WIB).
#      Variabel di bawah ditulis dalam WIB; script yang mengonversi.
#      Jam komputer TIDAK diubah.
#
# ULANG-ULANG: script ini mengganti rule tiap dijalankan (flush INPUT dulu),
#      jadi setelah mengubah variabel uji cukup `sh /root/soal14.sh` lagi.
#      (Pen-Pen tidak punya rule lain sebelumnya.)
# ============================================================================

# ---- JADWAL (WIB) — ubah bagian ini untuk pengujian ----
PILOT_START="08:00"
PILOT_STOP="16:00"
PILOT_DAYS="Mon,Tue,Wed,Thu,Fri"
STAF_START="17:00"
STAF_STOP="23:00"

# --- IP yang relevan ---
UNIT01=192.228.4.66; UNIT02=192.228.4.67; UNIT00=192.228.4.68; SACHIEL=192.228.3.130
LILITH=192.228.4.74; ADAM=192.228.4.75
ENTRY=192.228.4.50;  DUMMY=192.228.4.51;  SPY=192.228.4.102

# WIB -> UTC (-7 jam; wrap tengah malam)
wib2utc() {
  h=$((10#${1%%:*})); m=$((10#${1##*:}))
  t=$((h*60 + m - 420)); while [ "$t" -lt 0 ]; do t=$((t+1440)); done
  printf '%02d:%02d' $((t/60)) $((t%60))
}
P_START=$(wib2utc "$PILOT_START"); P_STOP=$(wib2utc "$PILOT_STOP")
S_START=$(wib2utc "$STAF_START");  S_STOP=$(wib2utc "$STAF_STOP")

echo "==> [Pen-Pen] Jadwal  WIB : Pilot $PILOT_START-$PILOT_STOP ($PILOT_DAYS) | Staf $STAF_START-$STAF_STOP (tiap hari)"
echo "==> [Pen-Pen] Ekuiv. UTC : Pilot $P_START-$P_STOP | Staf $S_START-$S_STOP"
echo "==> [Pen-Pen] Firewall SEBELUM:"
iptables -S INPUT

# --- bangun ulang INPUT dari nol (idempoten terhadap perubahan variabel) ---
iptables -F INPUT
add() { iptables -A INPUT "$@"; }

# 1) balasan koneksi keluar Pen-Pen tetap masuk (ping keluar, dsb)
add -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

# 2) Terduga Dummy System: SELALU ditolak (ping & TCP 80), tidak lewat jadwal
for s in "$ENTRY" "$DUMMY" "$SPY"; do
  add -s "$s" -p icmp --icmp-type echo-request -j REJECT --reject-with icmp-port-unreachable
  add -s "$s" -p tcp --dport 80 -j REJECT --reject-with tcp-reset
done

# 3) Pilot: hanya pada jamnya dan Senin-Jumat (ping & TCP 80)
add -m time --utc --timestart "$P_START" --timestop "$P_STOP" \
    --weekdays "$PILOT_DAYS" -s "$UNIT01" -p icmp --icmp-type echo-request -j ACCEPT
add -m time --utc --timestart "$P_START" --timestop "$P_STOP" \
    --weekdays "$PILOT_DAYS" -s "$UNIT01" -p tcp --dport 80 -j ACCEPT
add -m time --utc --timestart "$P_START" --timestop "$P_STOP" \
    --weekdays "$PILOT_DAYS" -s "$UNIT02" -p icmp --icmp-type echo-request -j ACCEPT
add -m time --utc --timestart "$P_START" --timestop "$P_STOP" \
    --weekdays "$PILOT_DAYS" -s "$UNIT02" -p tcp --dport 80 -j ACCEPT
add -m time --utc --timestart "$P_START" --timestop "$P_STOP" \
    --weekdays "$PILOT_DAYS" -s "$UNIT00" -p icmp --icmp-type echo-request -j ACCEPT
add -m time --utc --timestart "$P_START" --timestop "$P_STOP" \
    --weekdays "$PILOT_DAYS" -s "$UNIT00" -p tcp --dport 80 -j ACCEPT
add -m time --utc --timestart "$P_START" --timestop "$P_STOP" \
    --weekdays "$PILOT_DAYS" -s "$SACHIEL" -p icmp --icmp-type echo-request -j ACCEPT
add -m time --utc --timestart "$P_START" --timestop "$P_STOP" \
    --weekdays "$PILOT_DAYS" -s "$SACHIEL" -p tcp --dport 80 -j ACCEPT

# 4) Staf Geofront: pada jamnya, setiap hari (tanpa --weekdays)
add -m time --utc --timestart "$S_START" --timestop "$S_STOP" \
    -s "$LILITH" -p icmp --icmp-type echo-request -j ACCEPT
add -m time --utc --timestart "$S_START" --timestop "$S_STOP" \
    -s "$LILITH" -p tcp --dport 80 -j ACCEPT
add -m time --utc --timestart "$S_START" --timestop "$S_STOP" \
    -s "$ADAM"   -p icmp --icmp-type echo-request -j ACCEPT
add -m time --utc --timestart "$S_START" --timestop "$S_STOP" \
    -s "$ADAM"   -p tcp --dport 80 -j ACCEPT

# 5) Pilot & Staf di LUAR jamnya: ditolak (rule window di atas tidak cocok,
#    paket sampai di sini). Lainnya tidak kena rule apa pun = bebas.
for s in "$UNIT01" "$UNIT02" "$UNIT00" "$SACHIEL" "$LILITH" "$ADAM"; do
  add -s "$s" -p icmp --icmp-type echo-request -j REJECT --reject-with icmp-port-unreachable
  add -s "$s" -p tcp --dport 80 -j REJECT --reject-with tcp-reset
done

echo "==> [Pen-Pen] Firewall SETELAH + counter:"
iptables -L INPUT -v -n
echo "==> [Pen-Pen] Selesai. Bukti: sh /root/verify14.sh <pilot_start> <pilot_stop> <staf_start> <staf_stop>  (di Unit-01, Lilith, Spy)"
