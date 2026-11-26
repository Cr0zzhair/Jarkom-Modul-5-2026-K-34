#!/bin/bash
# ============================================================================
# cek20.sh — Bukti lengkap SOAL 20 dalam satu running.
# Jalankan di node masing-masing:  sh /root/cek20.sh
# Script tahu posisinya dari hostname:
#   Gendo       : baris rule + rute ringkas + ping Yui + file backup
#   Magi-Casper : baris rule + cek fungsi (policy DROP, anti-ping, 5000)
#   Tokyo3-Core : baris rule + cek fungsi (limit, SCAN-NERV, DROP)
# Semua hasil siap screenshot.
# ============================================================================

PASS=0; FAIL=0; INFO=0
ok()   { echo "  [PASS] $1"; PASS=$((PASS+1)); }
bad()  { echo "  [FAIL] $1"; FAIL=$((FAIL+1)); }
info() { echo "  [INFO] $1"; INFO=$((INFO+1)); }

echo "==============================================================="
echo " CEK SOAL 20 — node: $(hostname -s)"
echo "==============================================================="

# ---------- bukti baris (berlaku semua node) ----------
echo ""
echo "-- [1] Jumlah baris rule (harus sama dgn tabel script soal20) --"
F=$(iptables -S | wc -l); N=$(iptables -t nat -S | wc -l)
echo "  iptables -S       = $F baris"
echo "  iptables -t nat -S = $N baris"
ok "baris tercatat (bandingkan manual dgn tabel awal/pulih-1/pulih-2)"

echo ""
echo "-- [2] File backup --"
for f in /root/$(echo "$(hostname -s)" | tr 'A-Z' 'a-z').rules; do
  if [ -s "$f" ]; then ok "backup ada: $f ($(wc -l < "$f") baris)"; else bad "backup hilang/kosong: $f"; fi
done

# ---------- per node ----------
case "$(hostname -s)" in

  Gendo)
    echo ""
    echo "-- [3] Fungsi Gendo --"
    ping -c2 -W2 192.228.4.110 >/dev/null 2>&1 && ok "ping Yui (downstream) jalan" || bad "ping Yui mati"
    ip route | grep -q "192.228.4.80/28" && ok "rute ringkas 4.80/28 ada" || bad "rute ringkas hilang"
    ip route | grep -q "192.228.4.72/29" && ok "rute Dogma 4.72/29 ada" || bad "rute Dogma hilang"
    iptables -t nat -S | grep -q MASQUERADE && ok "NAT MASQUERADE ada" || bad "NAT hilang"
    iptables -S | grep -q "P FORWARD DROP" && ok "policy FORWARD DROP (soal 5)" || bad "policy FORWARD bukan DROP"
    [ -f /root/gendo-rute.sh ] && ok "/root/gendo-rute.sh ada (pulih rute)" || bad "gendo-rute.sh hilang"
    ;;

  Magi-Casper)
    echo ""
    echo "-- [3] Fungsi Casper (hardening 11+12 pulih) --"
    iptables -S INPUT | grep -q "P INPUT DROP" && ok "policy INPUT DROP" || bad "policy bukan DROP"
    iptables -S INPUT | grep -q icmp && ok "anti-ping (soal 11) ada" || bad "anti-ping hilang"
    iptables -S INPUT | grep -q "dport 5000" && ok "izin TCP 5000 (soal 12) ada" || bad "izin 5000 hilang"
    iptables -S INPUT | grep -q ESTABLISHED && ok "ESTABLISHED,RELATED ada" || bad "ESTABLISHED hilang"
    ;;

  Tokyo3-Core)
    echo ""
    echo "-- [3] Fungsi Tokyo3-Core (rule 15+16 pulih) --"
    iptables -S INPUT | grep -q "limit" && ok "rate-limit ping (soal 15) ada" || bad "limit hilang"
    iptables -S INPUT | grep -q "SCAN-NERV" && ok "rule SCAN-NERV (soal 16) ada" || bad "SCAN-NERV hilang"
    iptables -S INPUT | grep -q "icmp.*DROP" && ok "DROP kelebihan ping ada" || bad "DROP hilang"
    ;;
esac

echo ""
echo "==============================================================="
if [ "$FAIL" = "0" ]; then
  echo "=> SOAL 20 ($(hostname -s)): SEMUA PASS ($PASS pass, $INFO info)"
else
  echo "=> SOAL 20 ($(hostname -s)): ADA $FAIL FAIL (lihat di atas)"
fi
echo "==============================================================="
