#!/bin/bash
# ============================================================================
# soal11.sh — SOAL 11: Casper harus jadi HANTU (tidak boleh diping siapa pun).
#
# DIJALANKAN DI : node **Magi-Casper**
# CARA PAKAI    : nano /root/soal11.sh -> paste -> sh /root/soal11.sh
#
# ATURAN:
#   - Semua ping MASUK (icmp echo-request) ke Casper → DROP (termasuk
#     tetangga satu switch Balthasar).
#   - Casper TETAP bisa ping keluar: balasannya (echo-reply) masuk sebagai
#     ESTABLISHED, tidak kena rule ini (rule hanya menyasar echo-request).
#   - Layanan TCP 5000 Casper TETAP HIDUP (rule hanya untuk icmp).
# ============================================================================

add_rule() { iptables -C INPUT "$@" 2>/dev/null || iptables -A INPUT "$@"; }

echo "==> [Casper] Pasang rule anti-ping..."
add_rule -p icmp --icmp-type echo-request -j DROP

echo "==> [Casper] Rule INPUT saat ini:"
iptables -S INPUT

echo "==> [Casper] Selesai. Casper sekarang 'hantu':"
echo "    - ping ke Casper dari mana pun = gagal"
echo "    - ping dari Casper ke luar = tetap jalan"
echo "    - TCP 5000 = tetap hidup"
echo "==> Bukti: jalankan verify11.sh di Magi-Balthasar / Lilith / Magi-Casper."
