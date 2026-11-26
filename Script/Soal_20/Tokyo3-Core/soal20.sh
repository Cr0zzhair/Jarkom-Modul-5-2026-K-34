#!/bin/bash
# ============================================================================
# soal20.sh — SOAL 20: Uji kebakaran (backup/destroy/restore x2) — TOKYO3-CORE.
#
# DIJALANKAN DI : node **Tokyo3-Core** (192.228.4.106 — rule soal 15 + 16)
# CARA PAKAI    : paste blok cat > ... << 'EOF' di terminal -> jalan sendiri
#
# Dua siklus: simpan (iptables-save) -> hancur (flush semua tabel) ->
# pulih (iptables-restore) -> cek (jumlah baris sama + fungsi jalan:
# limit ping ada, rule SCAN-NERV ada, layanan 80/8080 tetap dijawab).
# ============================================================================

NAME=tokyo3-core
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
  iptables -S INPUT | grep -q "limit" && echo "       [OK] rate-limit ping (soal 15) ada" || echo "       [FAIL] limit hilang"
  iptables -S INPUT | grep -q "SCAN-NERV" && echo "       [OK] rule SCAN-NERV (soal 16) ada" || echo "       [FAIL] SCAN-NERV hilang"
  iptables -S INPUT | grep -q "DROP" && echo "       [OK] rule DROP ada" || echo "       [FAIL] DROP hilang"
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
echo "==> Selesai. Uji layanan: sh /root/verify20-tokyo3.sh di Lilith"
