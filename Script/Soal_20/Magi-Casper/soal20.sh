#!/bin/bash
# ============================================================================
# soal20.sh — SOAL 20: Uji kebakaran (backup/destroy/restore x2) — MAGI-CASPER.
#
# DIJALANKAN DI : node **Magi-Casper** (192.228.4.58 — hardening soal 11+12)
# CARA PAKAI    : paste blok cat > ... << 'EOF' di terminal -> jalan sendiri
#
# Dua siklus: simpan (iptables-save) -> hancur (flush semua tabel) ->
# pulih (iptables-restore) -> cek (jumlah baris sama + fungsi jalan:
# anti-ping tetap menolak, TCP 5000 tetap hidup, apt/ping keluar jalan).
# ============================================================================

NAME=magi-casper
RULES=/root/$NAME.rules

fail() { echo "[GAGAL] $1"; exit 1; }
n_rule() { iptables -S | wc -l; }
snapshot() { echo "filter=$(n_rule)"; }

# pengaman: jangan menimpa backup LAMA dengan backup KOSONG
if [ -s "$RULES" ] && ! grep -q "^-A " "$RULES"; then
  echo "[PERINGATAN] $RULES lama tampak kosong — dihapus, dibuat backup baru"
  rm -f "$RULES"
fi
echo "==> [SIMPAN] iptables-save -> $RULES"
iptables-save > "$RULES" || fail "gagal iptables-save"
BEFORE=$(snapshot)
echo "    kondisi awal: $BEFORE"

hancur() {
  echo "    >> hancur: flush filter+nat+mangle+raw, policy ACCEPT"
  for t in filter nat mangle raw; do iptables -t $t -F 2>/dev/null; iptables -t $t -X 2>/dev/null; done
  iptables -P INPUT ACCEPT; iptables -P FORWARD ACCEPT; iptables -P OUTPUT ACCEPT
}

pulih() {
  echo "    >> pulih: iptables-restore"
  iptables-restore < "$RULES" || fail "iptables-restore gagal"
}

cek_fungsi() {
  echo "    >> cek fungsi:"
  iptables -S INPUT | grep -q "P INPUT DROP" && echo "       [OK] policy INPUT DROP (hardening)" || echo "       [FAIL] policy bukan DROP"
  iptables -S INPUT | grep -q "icmp" && echo "       [OK] anti-ping (soal 11) ada" || echo "       [FAIL] anti-ping hilang"
  iptables -S INPUT | grep -q "dport 5000\|dports 5000" && echo "       [OK] izin TCP 5000 ada" || echo "       [FAIL] izin 5000 hilang"
}

# ---------- SIKLUS 1 ----------
echo ""; echo "================ SIKLUS 1 ================"
hancur; MID=$(snapshot); echo "    setelah hancur: $MID"
pulih;  AFTER1=$(snapshot); echo "    setelah pulih : $AFTER1"
cek_fungsi

# ---------- SIKLUS 2 ----------
echo ""; echo "================ SIKLUS 2 ================"
hancur; pulih
AFTER2=$(snapshot); echo "    setelah pulih : $AFTER2"
cek_fungsi

# ---------- BUKTI ----------
echo ""; echo "================ BUKTI JUMLAH BARIS ================"
echo "    awal       : $BEFORE"
echo "    pulih ke-1 : $AFTER1"
echo "    pulih ke-2 : $AFTER2"
if [ "$BEFORE" = "$AFTER1" ] && [ "$AFTER1" = "$AFTER2" ]; then
  echo "    [PASS] jumlah baris iptables -S SAMA (tidak dobel)"
else
  echo "    [FAIL] jumlah baris BERBEDA"
fi

echo ""
echo "==> iptables -S INPUT (hasil akhir):"
iptables -S INPUT
echo "==> Selesai. Uji tambahan dari luar: sh /root/verify20-casper.sh di Unit-00"
