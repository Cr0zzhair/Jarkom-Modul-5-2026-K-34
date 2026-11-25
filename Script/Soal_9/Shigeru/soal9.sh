#!/bin/bash
# ============================================================================
# soal9.sh — SOAL 9: perbaiki sabotase routing di SHIGERU
#            (dijalankan SETELAH asisten menjalankan break_routing.sh).
#
# DIJALANKAN DI : node **Shigeru**
# CARA PAKAI    : sh /root/soal9.sh  (idempoten, aman diulang)
#
# ANALISIS GEJALA (untuk laporan):
#   - Armisael masih bisa ping gateway-nya (192.228.4.81) → LAN Monolith dan
#     interface Shigeru SEHAT.
#   - Lilith tidak dapat jawaban dari Armisael → paket balasan Armisael
#     (tujuan subnet Dogma) MATI di Shigeru → kemungkinan besar default route
#     Shigeru ke atas (Gendo) dihapus/diubah oleh break_routing.sh,
#     dan/atau ada rute statis palsu yang ditambahkan.
# PERBAIKAN: hapus semua rute statis palsu, pulihkan rute yang benar.
# ============================================================================

echo "==> [Shigeru] Rute SEBELUM perbaikan (diagnosis):"
ip route

echo "==> [Shigeru] Hapus semua rute statis non-connected..."
ip route show | grep -v "proto kernel" | while read -r line; do
  ip route del $line 2>/dev/null
done

echo "==> [Shigeru] Pulihkan konfigurasi yang benar..."
sysctl -w net.ipv4.ip_forward=1 >/dev/null

# IP interface (kalau sempat diubah, dikembalikan)
add_ip() { ip addr show dev "$2" 2>/dev/null | grep -q "$1" || ip addr add "$1" dev "$2"; }
add_ip "192.228.4.154/30" eth0   # link ke Gendo
add_ip "192.228.4.157/30" eth1   # link ke Makoto
add_ip "192.228.4.81/29"  eth2   # Switch-Monolith (gateway)

# rute yang benar: default ke ATAS (Gendo) + Radar via Makoto
ip route replace default via 192.228.4.153
ip route replace 192.228.4.88/29 via 192.228.4.158

echo "==> [Shigeru] Rute SETELAH perbaikan:"
ip route

echo "==> [Shigeru] Tes ke atas (Gendo .153):"
ping -c2 -W2 192.228.4.153 >/dev/null 2>&1 && echo "[OK] link ke Gendo" || echo "[GAGAL] link ke Gendo"
echo "==> Lanjut: jalankan Lilith/verify9.sh di Lilith (ping Armisael)."
