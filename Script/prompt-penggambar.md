# Perintah untuk Agent Penggambar — Pohon IP (Soal 1)

Gunakan perintah berikut untuk membuat **gambar pohon IP** yang rapi dan jelas.

---

## Perintah Utama

> Buat sebuah diagram "pohon IP" (IP tree) untuk pembagian subnet VLSM.
> Akar pohon adalah blok alamat `192.228.0.0/21`.
> Di bawah akar, gambarkan SEMUA subnet berikut sebagai cabang/daun,
> berurutan dari atas ke bawah (alokasi first-fit dari kebutuhan terbesar):

```
192.228.0.0/23    Quarters (500 host)      gateway 192.228.0.1
192.228.2.0/24    Comm-Net (200)           gateway 192.228.2.1
192.228.3.0/25    Hangar-Crew (100)        gateway 192.228.3.1
192.228.3.128/26  Sachiel (55)             gateway 192.228.3.129
192.228.3.192/27  Medic (26)               gateway 192.228.3.193
192.228.3.224/27  Relay-Node (25)          gateway 192.228.3.225
192.228.4.0/27    Garden-Staff (14)        gateway 192.228.4.1
192.228.4.32/28   Dock-Crew (12)           gateway 192.228.4.33
192.228.4.48/29   Lab (5)                  gateway 192.228.4.49
192.228.4.56/29   Terminal (3)             gateway 192.228.4.57
192.228.4.64/29   Cage (3)                 gateway 192.228.4.65
192.228.4.72/29   Dogma (2)                gateway 192.228.4.73
192.228.4.80/29   Monolith (2)             gateway 192.228.4.81
192.228.4.88/29   Radar-Array (4)          gateway 192.228.4.89
192.228.4.96/30   Archive-Vault (1)        gateway 192.228.4.97
192.228.4.100/30  Intel/Spy (1)            gateway 192.228.4.101
192.228.4.104/30  Cmd/Tokyo3-Core (1)      gateway 192.228.4.105
192.228.4.108/30  Gendo-Yui (link)
192.228.4.112/30  Yui-Shinji (link)
192.228.4.116/30  Yui-Rei (link)
192.228.4.120/30  Yui-Mari (link)
192.228.4.124/30  Gendo-Hikari (link)
192.228.4.128/30  Hikari-Kaworu (link)
192.228.4.132/30  Gendo-Asuka (link)
192.228.4.136/30  Asuka-Kensuke (link)
192.228.4.140/30  Asuka-Ritsuko (link)
192.228.4.144/30  Gendo-Kaji (link)
192.228.4.148/30  Gendo-Misato (link)
192.228.4.152/30  Gendo-Shigeru (link)
192.228.4.156/30  Shigeru-Makoto (link)
192.228.4.160/30  Gendo-Fuyutsuki (link)
192.228.4.164/30  Fuyutsuki-Maya (link)
192.228.4.168/30  Fuyutsuki-Toji (link)
```

## Aturan Visual

1. **Tandai (lingkari / warnai merah) 5 subnet** pada jalur Dummy-Plug → Armisael:
   - `Lab` (192.228.4.48/29)
   - `Asuka-Ritsuko` (192.228.4.140/30)
   - `Gendo-Asuka` (192.228.4.132/30)
   - `Gendo-Shigeru` (192.228.4.152/30)
   - `Monolith` (192.228.4.80/29)
2. Subnet **LAN** beri warna hijau, subnet **link** beri warna kuning.
3. Tulis lengkap: `network/prefix` + nama + jumlah host (untuk LAN) atau "link".
4. Tampilkan **gateway** untuk tiap subnet LAN.
5. Susun rapi dari atas ke bawah, arah anak panah dari akar ke daun.

## Gaya

- Tema bersih, font monospace/tech (warna gelap di atas latar terang).
- Judul: "Pohon IP VLSM — 192.228.0.0/21".
- Tambahkan keterangan legenda warna di pojok.
