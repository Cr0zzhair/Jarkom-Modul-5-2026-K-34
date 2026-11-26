#!/bin/bash
# ============================================================================
# soal13.sh — SOAL 13: Brankas Balthasar (whitelist TCP 5000/5001).
#
# DIJALANKAN DI : node **Mag-Balthasar** (192.228.4.59, Switch-Terminal)
# CARA PAKAI    : nano /root/soal13.sh -> paste -> sh /root/soal13.sh
#
# ATURAN:
#   - Yang BOLEH ke TCP 5000/5001: Magi-Casper (.58) + 4 Pilot
#     (Unit-01 .66, Unit-02 .67, Unit-00 .68 di Cage;  achiel .130 di Bunker).
#   - Node lain, TERMASUK Melchior (.60) yang satu switch (tidak lewat router,
#     jadi rule harus di node Balthasar sendiri, bukan di Fuyutsuki):
#     langsung DITOLAK pakai REJECT --reject-with tcp-reset
#     (klien nc langsung "Connection refused", bukan menggantung sampai timeout).
#   - Lalu lintas lain TIDAK diganggu: tidak ada policy DROP, INPUT biarkan
#     ACCEPT; ESTABLISHED,RELATED di atas agar balasan koneksi keluar Balthasar
#     (ping 8.8.8.8, dsb) tetap masuk.
# ============================================================================

CASPER=192.228.4.58
UNIT01=192.228.4.66
UNIT02=192.228.4.67
UNIT00=192.228.4.68
SACHIEL=192.228.3.130

echo "==> [Balthasar] Firewall SEBELUM (diagnosis):"
iptables -S INPUT

# idempoten: rule whitelist + reject hanya ditambah sekali
add() { iptables -C INPUT "$@" 2>/dev/null || iptables -A INPUT "$@"; }

# 1) balasan koneksi keluar Balthasar tetap masuk (agar ping 8.8.8.8 jalan)
add -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

# 2) whitelist TCP 5000/5001: Casper + semua Pilot
for s in "$CASPER" "$UNIT01" "$UNIT02" "$UNIT00" "$SACHIEL"; do
  add -s "$s" -p tcp -m multiport --dports 5000,5001 -j ACCEPT
done

# 3) sisanya ke 5000/5001 langsung ditolak (REJECT tcp-reset, bukan DROP)
add -p tcp -m multiport --dports 5000,5001 -j REJECT --reject-with tcp-reset

echo "==> [Balthasar] Firewall SETELAH:"
iptables -S INPUT

echo "==> [Balthasar] Selesai:"
echo "    - TCP 5000/5001 hanya untuk Casper + Pilot (Cage/Bunker)"
echo "    - node lain (termasuk Melchior satu switch): REJECT seketika"
echo "    - traffic lain tak tersentuh; ping keluar tetap jalan"
echo "==> Bukti: sh /root/verify13.sh  (di Unit-01, Lilith, Melchior)"
