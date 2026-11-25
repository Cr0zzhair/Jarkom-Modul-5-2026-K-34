#!/bin/bash
# ============================================================================
# soal10.sh — SOAL 10 (bagian MISATO): perbaiki sabotase break_nat.sh di Misato.
#
# DIJALANKAN DI : node **Misato** (setelah asisten menjalankan break_nat.sh)
# CARA PAKAI    : sh /root/soal10.sh  (idempoten)
#
# ANALISIS GEJALA (untuk laporan):
#   - Cage (Unit-01/02/00) tidak bisa ping 8.8.8.8, tapi Spy di Intel normal
#     → kerusakan ada di jalur KHUSUS Cage = Misato.
#   - break_nat.sh kemungkinan menambah rule NAT palsu di Misato yang MENGUBAH
#     alamat sumber trafic Cage menjadi di luar prefix internal (192.228.0.0/21)
#     → rule masquerade Gendo (hanya cocok untuk -s 192.228.0.0/21) tidak
#     mencocokkan lagi → balasan internet tidak pernah kembali.
#   - Spy lewat Kaji (tidak kena rule Misato) → tetap normal.
#   - Ping Cage→Lilith tetap jalan karena antar-LAN tidak melewati NAT.
# PERBAIKAN: Misato BUKAN router NAT — tabel nat-nya harus KOSONG.
# ============================================================================

echo "==> [Misato] Tabel nat SEBELUM perbaikan (diagnosis):"
iptables -t nat -S

echo "==> [Misato] Flush seluruh tabel nat (Misato tidak boleh punya rule NAT)..."
iptables -t nat -F
iptables -t nat -X 2>/dev/null

echo "==> [Misato] Pastikan routing tetap benar..."
ip route replace default via 192.228.4.149

echo "==> [Misato] Tabel nat SETELAH perbaikan:"
iptables -t nat -S

echo "==> Lanjut: jalankan Gendo/soal10.sh di GENDO, lalu Unit-01/verify10.sh."
