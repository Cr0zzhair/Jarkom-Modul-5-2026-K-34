#!/bin/bash
# ============================================================================
# armisael19.sh — SOAL 19 (bagian node Armisael): blokir tetangga & gateway
# satu switch yang TIDAK lewat router (L2 langsung).
#
# DIJALANKAN DI : node **Armisael** (192.228.4.83, Switch-Monolith)
# CARA PAKAI    : paste blok cat > ... << 'EOF' di terminal -> jalan sendiri
#
# MENGAPA PERLU: isolasi utama ada di Shigeru (soal19.sh, FORWARD): semua
# trafik Armisael yang MELEWATI ROUTER diblok dua arah. Tapi trafik ke
# gateway (192.228.4.81) dan Zeruel (192.228.4.82) satu switch adalah L2
# langsung — tidak pernah menyentuh FORWARD Shigeru — jadi diblok DI SINI,
# di node Armisael (tujuannya bukan menjadikan Armisael lebih jujur, hanya
# menutup satu-satunya jalur yang tak terlihat router; pengkhianat tetap
# TIDAK dipercaya: aturan utamanya tetap di Shigeru).
# ============================================================================

GW=192.228.4.81       # Shigeru (gateway)
ZR=192.228.4.82       # Zeruel (tetangga satu switch)

echo "==> [Armisael] OUTPUT/INPUT SEBELUM:"
iptables -S OUTPUT; iptables -S INPUT

add() { iptables -C "$@" 2>/dev/null || iptables -A "$@"; }

# keluar: tidak boleh bicara ke siapa pun (gateway + tetangga + seluruh jaringan)
add OUTPUT -d "$GW" -j REJECT
add OUTPUT -d "$ZR" -j REJECT
add OUTPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT   # biar sesi shell tak putus
add OUTPUT -d 192.228.0.0/21 -j REJECT
add OUTPUT -o eth0 -j REJECT

# masuk: tidak boleh dihubungi (ping/nc dari gateway/tetangga/siapapun)
add INPUT -s "$GW" -j REJECT
add INPUT -s "$ZR" -j REJECT
add INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
add INPUT -s 192.228.0.0/21 -j REJECT
add INPUT -i eth0 -j REJECT

echo "==> [Armisael] SETELAH (masuk+keluar ditolak semua):"
iptables -S INPUT; iptables -S OUTPUT

echo "==> [Armisael] Selesai. Tes dari Armisael (semua HARUS gagal):"
ping -c1 -W2 8.8.8.8 >/dev/null 2>&1 && echo "[FAIL] ping Seele masih jalan" || echo "[PASS] ping Seele gagal"
ping -c1 -W2 "$ZR"   >/dev/null 2>&1 && echo "[FAIL] ping Zeruel masih jalan" || echo "[PASS] ping Zeruel gagal"
ping -c1 -W2 "$GW"   >/dev/null 2>&1 && echo "[FAIL] ping gateway masih jalan" || echo "[PASS] ping gateway gagal"
