# Laporan Praktikum Modul 5

**Komunikasi Data & Jaringan Komputer 2026 · Kelompok K-34**

| Nama                          | NRP        |
| ----------------------------- | ---------- |
| Muhammad Syadzili Abdul Muhyi | 5027251030 |
| Bambang Nasarillah Kurniawan  | 5027251110 |

![Topologi Operation Geofront](Asset/Pasted%20image%2020261125204325.png)

**Cara membaca laporan ini.** Setiap soal berisi lima bagian:

1. **Soal**: ringkasan perintah soal.
2. **Masalah awal dan yang diminta**: keadaan jaringan sebelum dikerjakan, apa yang diminta soal, apa yang harus kami lakukan, dan output yang menandakan soal selesai.
3. **Konfigurasi**: potongan inti skrip, lengkapnya ada di link file.
4. **Kronologi**: kondisi awal, apa yang harus diperbaiki, bagaimana kami memperbaikinya, lalu hasil akhir yang terlihat di screenshot.
5. **Penjelasan**: konsep singkat kenapa cara itu benar.

# Babak 1: Membangun Geofront

## Soal 1: VLSM

**Soal**
Bagi prefix kelompok dengan VLSM untuk 17 LAN + 16 link antar-router (prefix terkecil yang muat, urut dari kebutuhan terbesar). Tampilkan tabel dan pohon IP dengan jalur Dummy-Plug ke Armisael dilingkari, lalu jelaskan hitungan satu subnet.

**Masalah awal dan yang diminta**

- **Masalah awal**: kelompok kami hanya diberi satu blok `192.228.0.0/21` (2048 alamat), padahal ada 33 jaringan dengan kebutuhan host yang sangat berbeda (dari 500 host sampai 2 alamat untuk link router). Kalau semua diberi ukuran sama, alamat tidak akan cukup.
- **Yang diminta**: setiap jaringan mendapat blok sekecil mungkin yang masih muat, tanpa ada blok yang tumpang tindih.
- **Yang harus dilakukan**: urutkan kebutuhan dari terbesar, hitung prefix tiap subnet, lalu bagi alamat berurutan dari `192.228.0.0`.
- **Output yang diharapkan**: tabel 33 subnet (network, prefix, gateway, broadcast, usable, sisa) dan pohon IP.

**Konfigurasi**: file lengkap [`VLSM-Modul-5.xlsx`](VLSM-Modul-5.xlsx), pohon teks [`pohon-ip.txt`](Script/Soal_1/pohon-ip.txt)

| No           | Subnet                           | Host | Prefix | Network                   | Gateway       | Broadcast     | Usable | Sisa |
| ------------ | -------------------------------- | ---- | ------ | ------------------------- | ------------- | ------------- | ------ | ---- |
| 1            | Quarters                         | 500  | /23    | 192.228.0.0               | 192.228.0.1   | 192.228.1.255 | 510    | 9    |
| 2            | Comm-Net                         | 200  | /24    | 192.228.2.0               | 192.228.2.1   | 192.228.2.255 | 254    | 53   |
| 3            | Hangar-Crew                      | 100  | /25    | 192.228.3.0               | 192.228.3.1   | 192.228.3.127 | 126    | 25   |
| 4            | Sachiel (Bunker)                 | 55   | /26    | 192.228.3.128             | 192.228.3.129 | 192.228.3.191 | 62     | 6    |
| 5            | Medic (Pen-Pen + Medic-Bay)      | 26   | /27    | 192.228.3.192             | 192.228.3.193 | 192.228.3.223 | 30     | 3    |
| 6            | Relay-Node                       | 25   | /27    | 192.228.3.224             | 192.228.3.225 | 192.228.3.255 | 30     | 4    |
| 7            | Garden-Staff                     | 14   | /27    | 192.228.4.0               | 192.228.4.1   | 192.228.4.31  | 30     | 15   |
| 8            | Dock-Crew                        | 12   | /28    | 192.228.4.32              | 192.228.4.33  | 192.228.4.47  | 14     | 1    |
| 9            | **Lab (Entry + Dummy)**          | 5    | /29    | 192.228.4.48              | 192.228.4.49  | 192.228.4.55  | 6      | 0    |
| 10           | Terminal (3 MAGI)                | 3    | /29    | 192.228.4.56              | 192.228.4.57  | 192.228.4.63  | 6      | 2    |
| 11           | Cage (3 Unit)                    | 3    | /29    | 192.228.4.64              | 192.228.4.65  | 192.228.4.71  | 6      | 2    |
| 12           | Dogma (Lilith + Adam)            | 2    | /29    | 192.228.4.72              | 192.228.4.73  | 192.228.4.79  | 6      | 3    |
| 13           | **Monolith (Zeruel + Armisael)** | 2    | /29    | 192.228.4.80              | 192.228.4.81  | 192.228.4.87  | 6      | 3    |
| 14           | Radar-Array                      | 4    | /29    | 192.228.4.88              | 192.228.4.89  | 192.228.4.95  | 6      | 1    |
| 15           | Archive-Vault                    | 1    | /30    | 192.228.4.96              | 192.228.4.97  | 192.228.4.99  | 2      | 0    |
| 16           | Intel (Spy)                      | 1    | /30    | 192.228.4.100             | 192.228.4.101 | 192.228.4.103 | 2      | 0    |
| 17           | Cmd (Tokyo3-Core)                | 1    | /30    | 192.228.4.104             | 192.228.4.105 | 192.228.4.107 | 2      | 0    |
| 18 sampai 33 | 16 link antar-router             |      | /30    | 192.228.4.108 sampai .171 |               |               | 2      | 0    |

Link (/30, IP pertama = router atas, IP kedua = router bawah): Gendo-Yui `.108`, Yui-Shinji `.112`, Yui-Rei `.116`, Yui-Mari `.120`, Gendo-Hikari `.124`, Hikari-Kaworu `.128`, **Gendo-Asuka `.132`**, Asuka-Kensuke `.136`, **Asuka-Ritsuko `.140`**, Gendo-Kaji `.144`, Gendo-Misato `.148`, **Gendo-Shigeru `.152`**, Shigeru-Makoto `.156`, Gendo-Fuyutsuki `.160`, Fuyutsuki-Maya `.164`, Fuyutsuki-Toji `.168`.

![Soal 1, pohon IP](Asset/pohon_ip_vlsm_biner.png)
![Soal 1, tabel VLSM](Asset/Pasted%20image%2020261125204825.png)
Untuk lebih jelasnya: https://docs.google.com/spreadsheets/d/1nWLkk6sGuQMj0n7fwStMCdvfY8qxag5fzbwKKLLqln8/edit?usp=sharing

**Kronologi**

1. **Kondisi awal**: hanya ada satu blok /21 dan daftar kebutuhan host per jaringan dari soal.
2. **Yang harus diselesaikan**: menentukan ukuran blok tiap jaringan dan posisinya di dalam /21 tanpa bentrok.
3. **Cara kami mengerjakan**: kebutuhan diurutkan dari Quarters (500 host) sampai link router (2 alamat). Untuk tiap jaringan dicari prefix terkecil yang muat, lalu blok diambil tepat setelah blok sebelumnya. Contoh Lab (5 host + 1 gateway = 6 alamat): cari n terkecil dengan 2ⁿ - 2 ≥ 6, yaitu n = 3, sehingga prefix /29 (32 - 3). Blok berikutnya yang kosong adalah `192.228.4.48`, jadi network `.48`, gateway `.49`, host `.50` sampai `.54`, broadcast `.55`. Usable 6, terpakai 6, sisa 0.
4. **Hasil akhir**: 33 subnet terbagi rapi dan berakhir di `192.228.4.171`, masih jauh di bawah batas /21 (`192.228.7.255`). Jalur Dummy-Plug ke Armisael (Lab, link Gendo-Asuka, link Asuka-Ritsuko, link Gendo-Shigeru, Monolith) ditandai tebal di tabel dan dilingkari di pohon IP.

**Penjelasan**
Mengurutkan dari kebutuhan terbesar penting karena blok besar harus mulai di batas kelipatan ukurannya. Kalau blok kecil dibagi duluan, blok besar bisa terpaksa melompat dan menyisakan celah alamat yang terbuang.

## Soal 2: IP Router + IP Forwarding

**Soal**
Pasang topologi di GNS3, beri IP ke tiap interface router sesuai Soal 1, dan aktifkan IP forwarding di semua router. Hanya Gendo yang terhubung ke NAT1 lewat DHCP.

**Masalah awal dan yang diminta**

- **Masalah awal**: setelah topologi dipasang, semua router hanyalah container Linux kosong. Interface-nya belum punya IP, dan secara bawaan Linux **tidak meneruskan** paket yang bukan untuk dirinya sendiri. Jadi router belum bisa saling ping, apalagi menjadi jalur bagi jaringan lain.
- **Yang diminta**: setiap interface router mendapat IP sesuai tabel VLSM, dan setiap router mau meneruskan paket.
- **Yang harus dilakukan**: pasang IP di semua interface 17 router, aktifkan `ip_forward`, dan biarkan Gendo eth0 mengambil IP dari DHCP NAT1.
- **Output yang diharapkan**: `ip_forward = 1`, `ip -br addr` menampilkan IP yang benar, dan ping ke ujung lain setiap link berhasil.

**Konfigurasi**: [`soal23.sh`](Script/Soal_2_3/Gendo/soal23.sh) (dijalankan sekali di Gendo, push ke 17 router lewat console GNS3), fallback [`router.sh`](Script/Soal_2_3/Semua-Router/router.sh), persist [`autostart23.sh`](Script/Soal_2_3/Gendo/autostart23.sh)

```bash
# contoh Shigeru
sysctl -w net.ipv4.ip_forward=1
ip addr add 192.228.4.154/30 dev eth0   # link ke Gendo
ip addr add 192.228.4.157/30 dev eth1   # link ke Makoto
ip addr add 192.228.4.81/29  dev eth2   # gateway Switch-Monolith
# Gendo: eth0 memakai dhclient eth0 (IP dari NAT1)
```

![Soal 2, verifikasi IP Router dan IP Forwarding](Asset/Pasted%20image%2020261125205138.png)

**Kronologi**

1. **Kondisi awal**: interface router hanya punya alamat link-local IPv6, belum ada IPv4, dan `ip_forward = 0`. Ping antar-router tidak mungkin.
2. **Yang harus diperbaiki**: IPv4 di setiap interface dan kemampuan meneruskan paket.
3. **Cara kami memperbaikinya**: `soal23.sh` dijalankan di Gendo. Skrip ini login ke API GNS3, lalu mengirim perintah ke console tiap router: `ip addr add` untuk tiap interface dan `sysctl -w net.ipv4.ip_forward=1`. Gendo eth0 memakai `dhclient` sehingga mendapat `192.168.122.61/24` dari NAT1. `autostart23.sh` menulis konfigurasi yang sama ke `/etc/network/interfaces` supaya tidak hilang saat restart.
4. **Hasil akhir**: di screenshot, `verify2.sh` di Gendo menunjukkan `ip_forward = 1`, eth1 sampai eth8 sudah ber-IP sesuai tabel link, dan ping ke tujuh router tetangga (Yui, Hikari, Asuka, Kaji, Misato, Shigeru, Fuyutsuki) semuanya PASS.

**Penjelasan**
`ip_forward=1` membuat container Linux bertindak sebagai router. Karena `verify2.sh` dijalankan di semua router, setiap link teruji dari dua ujung. Gendo eth0 tidak diberi IP statis karena alamatnya dari DHCP NAT1 dan bisa berubah.

## Soal 3: Routing Statis + Summarization

**Soal**
Hubungkan semua subnet dengan routing statis sesedikit mungkin: router selain Gendo cukup default route ke atas + rute subnet di bawahnya; Gendo default ke NAT1; subnet satu cabang yang bisa digabung wajib diringkas. Buktikan Armisael bisa ping Lilith, Sachiel, dan Comm-Net.

**Masalah awal dan yang diminta**

- **Masalah awal**: setelah Soal 2, router hanya mengenal jaringan yang **menempel langsung** di interfacenya. Armisael (di bawah Shigeru) mengirim ping ke Lilith (di bawah Yui), tetapi Shigeru tidak tahu ke mana harus meneruskannya, jadi paket dibuang.
- **Yang diminta**: semua subnet saling terhubung dengan jumlah rute sesedikit mungkin, dan rute yang bisa digabung wajib diringkas.
- **Yang harus dilakukan**: router cabang diberi satu default route ke router di atasnya, router induk diberi rute ke subnet di bawahnya, Gendo diberi rute ke semua cabang (dengan ringkasan) dan default ke NAT1.
- **Output yang diharapkan**: ping Armisael ke Lilith, Sachiel, dan Comm-Net berhasil.

**Konfigurasi**: rute di [`soal23.sh`](Script/Soal_2_3/Gendo/soal23.sh); IP sementara node uji di `Script/Soal_2_3/{Armisael,Lilith,Sachiel,Comm-Net}/*-tmp.sh`

| Rute ringkas di Gendo         | Menggabungkan                                          |
| ----------------------------- | ------------------------------------------------------ |
| `192.228.4.112/29 via Yui`    | link Yui-Shinji `.112/30` + Yui-Rei `.116/30`          |
| `192.228.4.136/29 via Asuka`  | link Asuka-Kensuke `.136/30` + Asuka-Ritsuko `.140/30` |
| `192.228.4.80/28 via Shigeru` | Monolith `.80/29` + Radar `.88/29`                     |

```bash
# router cabang (contoh Shigeru): 1 default ke atas + rute subnet di bawahnya
ip route replace default via 192.228.4.153          # ke Gendo
ip route replace 192.228.4.88/29 via 192.228.4.158  # Radar via Makoto
```

![Soal 3, verifikasi Routing Statis](Asset/Pasted%20image%2020261125205601.png)

**Kronologi**

1. **Kondisi awal**: tabel rute tiap router hanya berisi subnet yang terhubung langsung. Ping Armisael ke subnet lain gagal karena router tidak tahu jalannya.
2. **Yang harus diperbaiki**: setiap router harus tahu arah ke subnet yang tidak menempel langsung.
3. **Cara kami memperbaikinya**: `soal23.sh` menambahkan `ip route replace default via <router atas>` di semua router cabang, rute ke subnet di bawahnya di router induk (contoh Shigeru: Radar via Makoto), dan di Gendo rute ke tiap cabang. Tiga pasang subnet yang bersebelahan diringkas menjadi satu rute (tabel di atas). Karena node akhir belum diberi IP (itu Soal 6), Armisael, Lilith, Sachiel, dan Comm-Net diberi IP sementara lewat `*-tmp.sh`.
4. **Hasil akhir**: di screenshot, `verify3.sh` di Armisael PASS untuk ketiga tujuan, dan ping manual ke Lilith (`192.228.4.74`) serta Sachiel (`192.228.3.130`) mendapat balasan 0% loss. TTL 60 menunjukkan paket melewati beberapa router.

**Penjelasan**
Router cabang tidak perlu tahu seluruh jaringan: semua yang tidak dikenal dilempar ke atas lewat default route. Hanya router induk yang menyimpan rute ke subnet di bawahnya. Dua blok yang bersebelahan dan sejajar batasnya bisa digabung menjadi satu CIDR yang lebih besar, sehingga jumlah rute di Gendo berkurang.

## Soal 4: NAT di Gendo

**Soal**
Beri seluruh jaringan akses internet lewat Gendo. Konfigurasi tidak boleh berubah saat IP NAT1 berganti, hanya traffic prefix internal yang di-NAT, antar-LAN tetap alamat asli, dan DNS harus jalan. Buktikan ping `8.8.8.8` dan `deb.debian.org` dari Armisael dan Lilith, serta counter rule NAT.

**Masalah awal dan yang diminta**

- **Masalah awal**: semua node memakai alamat privat `192.228.x.x` yang tidak dikenal internet. Paket dari Armisael memang bisa keluar lewat Gendo, tetapi balasan dari `8.8.8.8` tidak tahu harus kembali ke mana, sehingga ping ke internet gagal. Node juga belum punya DNS, jadi nama domain tidak bisa di-resolve.
- **Yang diminta**: semua jaringan internal bisa ke internet dengan alamat Gendo, tetap berfungsi walau IP NAT1 berganti, tanpa mengubah alamat traffic antar-LAN.
- **Yang harus dilakukan**: pasang satu rule NAT `MASQUERADE` di Gendo yang dibatasi ke prefix internal dan interface keluar eth0, lalu isi `resolv.conf` dengan nameserver.
- **Output yang diharapkan**: ping `8.8.8.8` dan `deb.debian.org` berhasil, counter rule MASQUERADE bertambah.

**Konfigurasi**: [`gendo.sh`](Script/Soal_4_5/Gendo/gendo.sh)

```bash
INTERNAL="192.228.0.0/21"
iptables -t nat -A POSTROUTING -s $INTERNAL -o eth0 -j MASQUERADE
# node: echo "nameserver 8.8.8.8" > /etc/resolv.conf
```

![Soal 4, verifikasi NAT di Gendo](Asset/Pasted%20image%2020261125205823.png)

**Kronologi**

1. **Kondisi awal**: Armisael bisa ping Lilith (Soal 3), tetapi ping ke `8.8.8.8` tidak mendapat balasan dan `deb.debian.org` tidak bisa di-resolve.
2. **Yang harus diperbaiki**: alamat sumber paket yang keluar ke internet harus diganti dengan alamat Gendo, dan node butuh server DNS.
3. **Cara kami memperbaikinya**: `gendo.sh` menambahkan rule `MASQUERADE` di chain POSTROUTING dengan syarat `-s 192.228.0.0/21 -o eth0`. Artinya hanya paket internal yang keluar lewat eth0 (ke NAT1) yang alamat sumbernya diganti. Node diberi `nameserver 8.8.8.8` di `/etc/resolv.conf`.
4. **Hasil akhir**: di screenshot, `verify4.sh` di Armisael PASS untuk ping `8.8.8.8` dan `deb.debian.org`. Di Gendo, `iptables -t nat -L POSTROUTING -v -n` menunjukkan rule MASQUERADE sudah dilewati 14 paket (988 byte), bukti paket benar-benar diterjemahkan oleh rule ini.

**Penjelasan**
`MASQUERADE` memakai IP interface eth0 **saat itu juga**, jadi tetap benar walaupun DHCP NAT1 memberi IP baru (berbeda dengan `SNAT --to-source <IP tetap>`). Traffic antar-LAN tidak pernah keluar lewat eth0, sehingga tidak kena NAT dan tetap membawa IP asli.

## Soal 5: Firewall Gendo

**Soal**
Di Gendo, ubah policy INPUT dan FORWARD menjadi DROP, lalu izinkan: (a) balasan koneksi, (b) internal ke internet, (c) antar-LAN, (d) internal ke Gendo. Loopback dan DHCP dari NAT1 tetap jalan; koneksi baru dari NAT1 ditolak. Semua di `gendo.sh`.

**Masalah awal dan yang diminta**

- **Masalah awal**: setelah Soal 4, Gendo menerima dan meneruskan **apa saja** (policy ACCEPT). Siapa pun dari sisi NAT1 bisa membuka koneksi baru ke Gendo atau ke jaringan internal. Gendo terbuka lebar.
- **Yang diminta**: Gendo menolak semua secara bawaan, lalu hanya membuka yang perlu: balasan koneksi, internal ke internet, antar-LAN, internal ke Gendo, loopback, dan DHCP dari NAT1.
- **Yang harus dilakukan**: ubah policy INPUT dan FORWARD menjadi DROP, lalu tambahkan rule ACCEPT satu per satu untuk tiap izin. Urutan penting: rule izin harus ada sebelum traffic penting terputus.
- **Output yang diharapkan**: `iptables -S` sesuai aturan, dan internet dari jaringan internal tetap jalan.

**Konfigurasi**: [`gendo.sh`](Script/Soal_4_5/Gendo/gendo.sh)

```bash
iptables -P INPUT DROP
iptables -P FORWARD DROP
iptables -A INPUT -i lo -j ACCEPT                                         # loopback
iptables -A INPUT   -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT  # (a)
iptables -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT  # (a)
iptables -A INPUT -i eth0 -p udp --sport 67 --dport 68 -j ACCEPT          # DHCP NAT1
iptables -A FORWARD -s $INTERNAL -o eth0 -j ACCEPT                        # (b)
iptables -A FORWARD -s $INTERNAL -d $INTERNAL -j ACCEPT                   # (c)
iptables -A INPUT -s $INTERNAL -j ACCEPT                                  # (d)
```

![Soal 5, verifikasi Firewall Gendo](Asset/Pasted%20image%2020261125210017.png)

**Kronologi**

1. **Kondisi awal**: policy INPUT dan FORWARD di Gendo masih ACCEPT, jadi tidak ada penyaringan sama sekali.
2. **Yang harus diperbaiki**: Gendo harus menolak koneksi baru dari luar, tanpa memutus internet dan routing untuk jaringan internal.
3. **Cara kami memperbaikinya**: `gendo.sh` mengubah kedua policy menjadi DROP, lalu menambahkan izin: loopback, `ESTABLISHED,RELATED` di INPUT dan FORWARD agar balasan dari internet bisa masuk, DHCP (UDP 67 ke 68) agar Gendo tetap dapat IP dari NAT1, FORWARD internal ke eth0, FORWARD antar-LAN, dan INPUT dari internal ke Gendo.
4. **Hasil akhir**: di screenshot, `verify5.sh` PASS untuk policy INPUT = DROP, FORWARD = DROP, dan rule MASQUERADE masih ada. Daftar `iptables -S` sama persis dengan rancangan. Di jendela Armisael, ping `8.8.8.8` tetap 0% loss, jadi firewall tidak merusak akses internet.

**Penjelasan**
Dengan policy DROP, semua yang tidak diizinkan tertolak. Koneksi baru dari sisi NAT1 tidak cocok dengan rule mana pun (sumbernya bukan internal dan bukan balasan), jadi dibuang. Balasan dari internet tetap masuk karena cocok dengan `ESTABLISHED,RELATED`.

## Soal 6: IP Statis Permanen Node Non-Router

**Soal**
Beri IP statis dan gateway ke semua node non-router sesuai aturan glosarium, dan simpan agar bertahan setelah restart. Tunjukkan `ip -br` dan ping ke gateway di Unit-01.

**Masalah awal dan yang diminta**

- **Masalah awal**: node akhir (Unit-01, Lilith, MAGI, dan lainnya) belum punya IP tetap. IP sementara dari Soal 3 dipasang dengan `ip addr add`, dan IP seperti itu **hilang** begitu container di-restart.
- **Yang diminta**: setiap node non-router mendapat IP statis (IP usable setelah gateway) dan gateway (IP usable pertama), dan konfigurasi tetap ada setelah restart.
- **Yang harus dilakukan**: tulis konfigurasi ke `/etc/network/interfaces` di 25 node, karena file itu dibaca otomatis setiap node dinyalakan.
- **Output yang diharapkan**: Unit-01 punya `192.228.4.66/29`, ping ke gateway `192.228.4.65` berhasil, dan konfigurasi tersimpan di file.

**Konfigurasi**: [`soal6.sh`](Script/Soal_6/Gendo/soal6.sh) (dijalankan dari Gendo, push ke 25 node sekaligus)

```
# /etc/network/interfaces (Unit-01, sesuai isi file di screenshot)
auto eth0
iface eth0 inet static
    address 192.228.4.66/29
    netmask 255.255.255.248
    gateway 192.228.4.65
```

![Soal 6, verifikasi IP Statis Permanen Unit-01](Asset/Pasted%20image%2020261125210216.png)

**Kronologi**

1. **Kondisi awal**: node non-router tidak punya IPv4 permanen. Setiap kali GNS3 dinyalakan ulang, node kembali tanpa alamat dan tidak bisa ke mana pun.
2. **Yang harus diperbaiki**: IP dan gateway harus ditulis ke tempat yang dibaca saat boot, bukan hanya dipasang di memori.
3. **Cara kami memperbaikinya**: `soal6.sh` dijalankan di Gendo dan mengirim isi `/etc/network/interfaces` ke console tiap node (address, netmask, gateway, dan nameserver), lalu menyalakan interface-nya. IP node ditentukan dari tabel Soal 1: gateway = IP usable pertama, node = IP usable berikutnya.
4. **Hasil akhir**: di screenshot, `verify6.sh` di Unit-01 PASS untuk ping gateway, IP `192.228.4.66/29`, dan konfigurasi tersimpan permanen. Ping manual ke `192.228.4.65` 0% loss, dan `cat /etc/network/interfaces` menunjukkan konfigurasi tertulis di file.

**Penjelasan**
IP yang dipasang dengan `ip addr` hanya ada di memori dan hilang saat container restart. GNS3 menjalankan `ifup` berdasarkan `/etc/network/interfaces` setiap node dinyalakan, jadi konfigurasi yang ditulis di file itu otomatis terpasang lagi.

## Soal 7: Membangunkan MAGI

**Soal**
Pasang `iptables` dan `netcat-traditional` di ketiga MAGI lewat `/root/<nama>.sh`, nyalakan listener (Casper 5000, Balthasar 5000 & 5001, Melchior 5000). Dari Lilith kirim pesan ke ketiganya dan ke port 5001 Balthasar, lalu tampilkan pesan yang diterima.

**Masalah awal dan yang diminta**

- **Masalah awal**: ketiga MAGI sudah ber-IP, tetapi belum menjalankan layanan apa pun. Kalau Lilith mencoba connect ke port 5000, tidak ada yang menjawab, dan paket `iptables`/`netcat-traditional` juga belum terpasang.
- **Yang diminta**: ketiga MAGI menyediakan layanan TCP di port yang ditentukan, dan pesan dari Lilith terbukti diterima.
- **Yang harus dilakukan**: install paket lewat internet (yang sudah jalan sejak Soal 4), nyalakan listener `nc` yang terus hidup, dan catat pesan yang masuk.
- **Output yang diharapkan**: 4 pesan dari Lilith muncul di MAGI penerima.

**Konfigurasi**: [`Casper`](Script/Soal_7/Magi-Casper/soal7.sh) · [`Balthasar`](Script/Soal_7/Magi-Balthasar/soal7.sh) · [`Melchior`](Script/Soal_7/Magi-Melchior/soal7.sh)

```bash
apt-get install -y iptables netcat-traditional
(while true; do nc -l -p 5000 | tee -a /root/terima-5000.log; done) &
```

![Soal 7, verifikasi MAGI listener](Asset/Pasted%20image%2020261125210529.png)

**Kronologi**

1. **Kondisi awal**: port 5000 dan 5001 di MAGI tertutup, sehingga `nc` dari Lilith langsung ditolak.
2. **Yang harus diperbaiki**: harus ada program yang mendengarkan di port tersebut, dan harus tetap hidup setelah satu koneksi selesai.
3. **Cara kami memperbaikinya**: skrip `soal7.sh` di tiap MAGI menjalankan `apt-get install` untuk kedua paket, lalu menyalakan `nc -l -p <port>` di dalam loop `while true` di background. Output-nya diteruskan ke `tee -a /root/terima-<port>.log` supaya pesan tampil sekaligus tersimpan.
4. **Hasil akhir**: di screenshot, `verify7.sh` di Lilith PASS untuk keempat tujuan (Casper:5000, Balthasar:5000, Balthasar:5001, Melchior:5000). Di jendela tiap MAGI, `cat terima-5000.log` menampilkan pesan yang dikirim Lilith, termasuk pesan manual seperti "TES dari Lilith -> Casper:5000".

**Penjelasan**
`nc -l -p <port>` membuka port TCP dan menunggu satu koneksi, lalu berhenti. Loop `while true` menyalakan ulang listener setelah tiap koneksi selesai, dan `tee` menampilkan pesan di layar sekaligus menyimpannya ke log sebagai bukti.

## Soal 8: Kondisi Normal Pen-Pen & Tokyo3-Core

**Soal**
Port 80 Pen-Pen dan Tokyo3-Core menjawab `Welcome to {hostname}`, port 8080 Tokyo3-Core menjawab `syifa imutz`. Tunjukkan `nc` dari Lilith ke ketiga port, dan bahwa port yang tidak dilayani (misalnya 22) langsung gagal.

**Masalah awal dan yang diminta**

- **Masalah awal**: Pen-Pen dan Tokyo3-Core belum punya layanan, jadi tidak ada yang menjawab di port 80 atau 8080.
- **Yang diminta**: membuat "kondisi normal" yang akan dipakai sebagai pembanding di soal berikutnya: port yang dilayani menjawab sesuai teks, port yang tidak dilayani langsung ditolak (bukan menggantung).
- **Yang harus dilakukan**: nyalakan listener `nc` yang mengirim teks sapaan di port 80 (dua node) dan 8080 (Tokyo3-Core), lalu uji dari Lilith termasuk ke port 22.
- **Output yang diharapkan**: 3 jawaban sesuai teks, koneksi ke port 22 gagal seketika.

**Konfigurasi**: [`Pen-Pen`](Script/Soal_8/Pen-Pen/soal8.sh) · [`Tokyo3-Core`](Script/Soal_8/Tokyo3-Core/soal8.sh)

```bash
(while true; do echo "Welcome to $(hostname)" | nc -l -p 80; done) &
(while true; do echo "syifa imutz" | nc -l -p 8080; done) &   # Tokyo3-Core saja
```

![Soal 8, verifikasi Pen-Pen dan Tokyo3-Core](Asset/Pasted%20image%2020261125210711.png)

**Kronologi**

1. **Kondisi awal**: `nc` dari Lilith ke port 80 dan 8080 tidak mendapat jawaban apa pun.
2. **Yang harus diperbaiki**: harus ada listener yang langsung mengirim teks sapaan setiap ada koneksi masuk.
3. **Cara kami memperbaikinya**: `soal8.sh` menjalankan `echo "Welcome to $(hostname)" | nc -l -p 80` di dalam loop. Begitu ada yang connect, teks dikirim, koneksi ditutup, dan loop menyalakan listener lagi. Tokyo3-Core mendapat listener kedua di 8080 dengan teks `syifa imutz`. Port 22 sengaja tidak diberi listener.
4. **Hasil akhir**: di screenshot, `verify8.sh` di Lilith PASS untuk keempat cek: Pen-Pen:80 menjawab "Welcome to Pen-Pen", Tokyo3-Core:80 menjawab "Welcome to Tokyo3-Core", Tokyo3-Core:8080 menjawab "syifa imutz", dan port 22 Pen-Pen ditolak dalam 0 detik. Perintah manual `nc -w 3 192.228.4.106 8080` juga menampilkan "syifa imutz".

**Penjelasan**
Port yang tidak punya listener dijawab kernel dengan paket **TCP RST**, sehingga `nc` langsung gagal (durasi sekitar 0 detik, exit code bukan 0). Kalau ada firewall yang **DROP**, `nc` justru menggantung sampai timeout. Karena itu durasi dan exit code dipakai sebagai bukti (nc busybox tidak mencetak pesan error).

# Babak 2: Sabotase & Hantu MAGI

## Soal 9: Sabotase Routing (Shigeru)

**Soal**
Jalankan `break_routing.sh` di Shigeru. Gejalanya: Lilith tidak mendapat jawaban dari Armisael, padahal Armisael masih bisa ping gateway-nya. Temukan semua penyebab, perbaiki, dan buktikan Lilith bisa ping Armisael lagi.

**Masalah awal dan yang diminta**

- **Masalah awal**: jaringan sudah normal sejak Soal 3, lalu `break_routing.sh` dijalankan di Shigeru tanpa kami tahu isinya. Setelah itu, ping Lilith ke Armisael tidak mendapat balasan. Anehnya, Armisael masih bisa ping gateway-nya sendiri (`192.228.4.81`, yaitu Shigeru eth2).
- **Yang diminta**: mencari semua kerusakan yang dibuat skrip sabotase, memperbaikinya, dan membuktikan ping Lilith ke Armisael berhasil lagi.
- **Yang harus dilakukan**: karena link Armisael ke Shigeru sehat, masalah dipersempit ke keputusan routing di Shigeru. Periksa tabel rute, `ip_forward`, dan rule yang bisa membuang paket, lalu kembalikan ke konfigurasi Soal 2 dan 3.
- **Output yang diharapkan**: ping Lilith ke Armisael (`192.228.4.83`) berhasil, disertai penjelasan penyebabnya.

**Konfigurasi**: [`soal9.sh`](Script/Soal_9/Shigeru/soal9.sh) di Shigeru

```bash
ip route show | grep -v "proto kernel" | while read -r line; do ip route del $line; done  # buang rute palsu
sysctl -w net.ipv4.ip_forward=1
ip route replace default via 192.228.4.153          # ke Gendo
ip route replace 192.228.4.88/29 via 192.228.4.158  # Radar via Makoto
```

![Soal 9, perbaikan routing di Shigeru](Asset/Pasted%20image%2020261125210929.png)
![Soal 9, verifikasi ping Lilith ke Armisael](Asset/Pasted%20image%2020261125211025.png)

**Kronologi**

1. **Kondisi awal**: setelah sabotase, Lilith ke Armisael gagal, tetapi Armisael ke gateway `192.228.4.81` berhasil. Artinya kabel, IP Armisael, dan switch Monolith sehat. Paket Lilith sampai ke Shigeru lewat Gendo, jadi kerusakan ada di cara Shigeru meneruskan paket (atau meneruskan balasan Armisael kembali ke atas).
2. **Yang harus diperbaiki**: **[PENYEBAB SOAL 9: menunggu info dari kelompok]**
3. **Cara kami memperbaikinya**: `soal9.sh` pertama menampilkan tabel rute SEBELUM perbaikan sebagai bahan diagnosis. Lalu skrip membuang semua rute statis (yang bukan `proto kernel`) agar rute palsu ikut hilang, menyalakan lagi `ip_forward=1`, dan memasang ulang dua rute yang benar: default ke Gendo (`192.228.4.153`) dan Radar via Makoto (`192.228.4.158`).
4. **Hasil akhir**: di screenshot pertama, tabel rute SETELAH perbaikan berisi default ke Gendo, rute Radar, dan tiga subnet terhubung langsung, dan tes ke Gendo OK. Di screenshot kedua, ping Lilith ke `192.228.4.83` 0% loss dan `verify9.sh` PASS.

**Penjelasan**
Gejala "Armisael bisa ping gateway, tapi Lilith tidak bisa ping Armisael" adalah tanda klasik bahwa lapisan fisik dan alamat sehat, sedangkan routing rusak. Ping butuh **dua arah**: permintaan dari Lilith ke Armisael dan balasan dari Armisael ke Lilith. Keduanya harus diteruskan Shigeru, jadi cukup satu arah saja yang rusak untuk membuat ping gagal.

## Soal 10: Sabotase NAT (Misato & Gendo)

**Soal**
Jalankan `break_nat.sh` di Misato dan Gendo. Gejalanya: Unit-01/02/00 di Cage tidak bisa ping `8.8.8.8`, sementara Spy di Intel normal dan Cage ke Lilith normal. Jelaskan kenapa Cage terdampak tapi Intel tidak, buktikan Unit-01 bisa ping `8.8.8.8`, dan sebutkan di router mana alamat sumber diterjemahkan.

**Masalah awal dan yang diminta**

- **Masalah awal**: internet sudah jalan sejak Soal 4, lalu `break_nat.sh` dijalankan di Misato dan Gendo. Setelahnya, Unit-01/02/00 (Cage, di bawah Misato) tidak bisa ping `8.8.8.8`. Padahal Spy (Intel, di bawah Kaji) masih bisa ke internet, dan Cage masih bisa ping Lilith.
- **Yang diminta**: menjelaskan kenapa hanya Cage yang kena, memperbaiki NAT, membuktikan Unit-01 bisa ping `8.8.8.8`, dan menyebutkan router tempat alamat sumber diterjemahkan.
- **Yang harus dilakukan**: bandingkan jalur Cage (lewat Misato) dan Intel (lewat Kaji). Karena antar-LAN normal, routing aman dan masalahnya ada di NAT. Periksa tabel nat Misato (seharusnya kosong) dan Gendo (seharusnya hanya satu rule MASQUERADE), lalu kembalikan.
- **Output yang diharapkan**: ping Unit-01 ke `8.8.8.8` berhasil, tabel nat Misato kosong, rule MASQUERADE Gendo benar, dan jawaban bahwa **alamat sumber diterjemahkan di Gendo**.

**Konfigurasi**: [`Misato/soal10.sh`](Script/Soal_10/Misato/soal10.sh) · [`Gendo/soal10.sh`](Script/Soal_10/Gendo/soal10.sh)

```bash
# Misato: bukan router NAT, jadi tabel nat harus kosong
iptables -t nat -F; iptables -t nat -X
# Gendo: pasang ulang satu-satunya rule NAT yang benar
iptables -t nat -F POSTROUTING
iptables -t nat -A POSTROUTING -s 192.228.0.0/21 -o eth0 -j MASQUERADE
```

![Soal 10, verifikasi ping Unit-01](Asset/Pasted%20image%2020261125211424.png)
![Soal 10, verifikasi tabel NAT Gendo](Asset/Pasted%20image%2020261125211507.png)

**Kronologi**

1. **Kondisi awal**: setelah sabotase, Unit-01 ke `8.8.8.8` gagal, Unit-01 ke Lilith berhasil, Spy ke `8.8.8.8` berhasil. Kerusakan hanya mengenai traffic Cage yang menuju internet.
2. **Yang harus diperbaiki**: **[PENYEBAB SOAL 10: menunggu info dari kelompok]**
3. **Cara kami memperbaikinya**: di Misato, `soal10.sh` menampilkan tabel nat SEBELUM perbaikan, lalu mengosongkannya (`iptables -t nat -F` dan `-X`) karena Misato hanya bertugas merutekan, bukan menerjemahkan alamat. Di Gendo, `soal10.sh` menampilkan tabel nat SEBELUM, membersihkan POSTROUTING, lalu memasang ulang satu rule yang benar: `MASQUERADE -s 192.228.0.0/21 -o eth0`.
4. **Hasil akhir**: di screenshot pertama, `verify10.sh` di Unit-01 PASS untuk ping `8.8.8.8` (internet Cage sembuh) dan ping Lilith (antar-LAN tetap normal), dan ping manual ke `8.8.8.8` 0% loss. Di screenshot kedua, tabel nat Gendo SETELAH perbaikan hanya berisi satu rule MASQUERADE dengan sumber `192.228.0.0/21` dan keluar eth0.

**Penjelasan**

- **Alamat sumber diterjemahkan di Gendo**, oleh rule `MASQUERADE -o eth0`. Misato hanya merutekan.
- **Cage ke Lilith normal** karena traffic antar-LAN tidak keluar lewat eth0 Gendo, jadi tidak pernah melewati NAT. Artinya kerusakan khusus pada penerjemahan ke internet.
- **Cage terdampak, Intel tidak**: traffic Cage lewat Misato, sedangkan Spy lewat Kaji yang tidak disabotase. Apa pun yang diubah di Misato hanya mengenai subnet di bawah Misato, yaitu Cage.

## Soal 11: Casper Jadi Hantu

**Soal**
Tidak ada perangkat yang boleh mem-ping Casper (termasuk satu switch), tetapi Casper tetap boleh mem-ping siapa saja dan layanan TCP 5000 tetap hidup. Buktikan ping dari Balthasar dan Lilith ke Casper gagal, sedangkan ping Casper ke keduanya berhasil.

**Masalah awal dan yang diminta**

- **Masalah awal**: Casper bisa di-ping oleh siapa pun, termasuk Balthasar dan Melchior yang berada di switch yang sama. Artinya keberadaan Casper mudah ditemukan.
- **Yang diminta**: Casper "tidak terlihat" lewat ping dari mana pun, tetapi Casper sendiri tetap bisa ping keluar dan layanan TCP 5000 tetap berjalan.
- **Yang harus dilakukan**: pasang rule di **Casper sendiri** yang hanya membuang ping masuk (ICMP echo-request). Rule tidak boleh di router, karena traffic Balthasar ke Casper dalam satu switch tidak pernah melewati router.
- **Output yang diharapkan**: ping Balthasar dan Lilith ke Casper gagal, ping Casper ke keduanya berhasil, `nc` ke port 5000 tetap tersambung.

**Konfigurasi**: [`soal11.sh`](Script/Soal_11/Magi-Casper/soal11.sh) di Magi-Casper

```bash
iptables -A INPUT -p icmp --icmp-type echo-request -j DROP
```

![Soal 11, verifikasi Casper jadi hantu](Asset/Pasted%20image%2020261125212000.png)

**Kronologi**

1. **Kondisi awal**: Casper menjawab ping dari Balthasar, Lilith, dan node lain.
2. **Yang harus diperbaiki**: Casper harus mengabaikan ping masuk, tanpa mengganggu ping keluar dan TCP 5000.
3. **Cara kami memperbaikinya**: `soal11.sh` menambahkan satu rule di INPUT Casper: paket ICMP tipe 8 (echo-request) di-DROP. Rule ini tidak menyentuh echo-reply (tipe 0) dan tidak menyentuh TCP.
4. **Hasil akhir**: di screenshot, `verify11.sh` di Lilith dan Balthasar PASS dengan keterangan ping ke Casper DITOLAK, dan ping manual Balthasar ke `192.228.4.58` 100% loss. `iptables -S INPUT` di Casper menampilkan rule `--icmp-type 8 -j DROP`. Perintah `echo halo | nc -w 2 192.228.4.58 5000` dari Lilith tetap terkirim, jadi TCP 5000 masih hidup.

**Penjelasan**
Rule hanya membuang **echo-request** (ping masuk). Saat Casper yang mem-ping, yang kembali ke Casper adalah **echo-reply**, jadi tidak kena rule. Rule dipasang di Casper sendiri supaya tetangga satu switch seperti Balthasar ikut terblokir. TCP 5000 tidak tersentuh karena rule khusus ICMP.

## Soal 12: Sabotase Firewall (Casper)

**Soal**
Jalankan `break_fw.sh` di Magi-Casper. Gejalanya: Casper tidak bisa ping `8.8.8.8` dan `apt-get update`, Unit-00 tidak bisa connect TCP 5000, sementara ping ke Casper tetap ditolak (itu benar). Perbaiki tanpa membatalkan hardening (policy INPUT tetap DROP). Buktikan `nc` Unit-00 ke Casper:5000 dan `apt-get update` di Casper berhasil.

**Masalah awal dan yang diminta**

- **Masalah awal**: setelah Soal 11, `break_fw.sh` dijalankan di Casper. Firewall Casper menjadi terlalu ketat: Casper tidak bisa ping `8.8.8.8`, `apt-get update` gagal, dan Unit-00 tidak bisa connect ke port 5000. Satu-satunya hal yang masih benar adalah ping ke Casper tetap ditolak.
- **Yang diminta**: memulihkan internet Casper dan layanan TCP 5000, **tanpa** membatalkan hardening: policy INPUT tetap DROP dan ping masuk tetap ditolak.
- **Yang harus dilakukan**: jangan ganti policy menjadi ACCEPT. Bersihkan chain INPUT lalu susun ulang dengan izin yang sempit: loopback, balasan koneksi, anti-ping Soal 11, dan TCP 5000 dari jaringan internal.
- **Output yang diharapkan**: policy INPUT tetap DROP, ping masuk tetap ditolak, `apt-get update` di Casper dan `nc` Unit-00 ke Casper:5000 berhasil.

**Konfigurasi**: [`soal12.sh`](Script/Soal_12/Magi-Casper/soal12.sh) di Magi-Casper

```bash
iptables -F INPUT
iptables -P INPUT DROP                                                    # hardening tetap
iptables -A INPUT -i lo -j ACCEPT
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT    # balasan koneksi keluar
iptables -A INPUT -p icmp --icmp-type echo-request -j DROP                # Soal 11 tetap
iptables -A INPUT -s 192.228.0.0/21 -p tcp --dport 5000 -j ACCEPT         # layanan TCP 5000
```

![Soal 12, verifikasi perbaikan Firewall Casper](Asset/Pasted%20image%2020261125212246.png)

**Kronologi**

1. **Kondisi awal**: setelah sabotase, paket dari Casper tetap bisa keluar, tetapi balasannya tidak pernah diterima. Koneksi Unit-00 ke port 5000 menggantung sampai timeout, tanda paketnya di-DROP (bukan ditolak RST seperti di Soal 8).
2. **Yang harus diperbaiki**: **[PENYEBAB SOAL 12: menunggu info dari kelompok]**
3. **Cara kami memperbaikinya**: `soal12.sh` menampilkan rule INPUT SEBELUM perbaikan, lalu mengosongkan chain INPUT dan menyusunnya ulang: policy tetap DROP, izinkan loopback, izinkan `ESTABLISHED,RELATED` agar balasan ping dan apt bisa masuk, pertahankan DROP untuk echo-request, dan izinkan TCP 5000 hanya dari `192.228.0.0/21`.
4. **Hasil akhir**: di screenshot, `verify12.sh` di Casper PASS untuk keempat cek: policy INPUT tetap DROP, ping masuk tetap ditolak, rule `ESTABLISHED,RELATED` ada, dan `apt-get update` berhasil. `verify12.sh` di Unit-00 PASS untuk `nc` ke Casper:5000. Di jendela Lilith, ping ke Casper tetap 100% loss, jadi hardening Soal 11 tidak ikut terbuka.

**Penjelasan**

- **Casper bisa mengirim tetapi tidak menerima balasan.** Paket ping/apt keluar lewat OUTPUT, tetapi balasannya masuk lewat INPUT yang ber-policy DROP. Tanpa rule `ESTABLISHED,RELATED`, balasan itu ikut dibuang.
- **Unit-00 gagal ke TCP 5000** karena tidak ada rule yang mengizinkan port 5000, sehingga koneksi jatuh ke policy DROP.
- Perbaikan hanya **menambah izin yang sempit**: loopback, balasan koneksi, dan TCP 5000 dari jaringan internal. Policy DROP dan anti-ping tetap ada.

## Soal 13: Brankas Balthasar

**Soal**
Balthasar menyimpan seluruh data Geofront, tetapi terlalu banyak pihak yang bisa mengetuk pintunya, termasuk tetangga satu switch. Hanya **Casper dan semua Pilot** (Unit-01, Unit-02, Unit-00, Sachiel) yang boleh menyambung ke **TCP 5000 dan 5001**. Node lain harus **langsung ditolak** di kedua port itu, bukan dibiarkan menggantung sampai timeout. Lalu lintas lain tidak boleh terganggu, dan Balthasar tetap harus bisa ping `8.8.8.8` serta menerima balasannya.

**Masalah awal dan yang diminta**
- **Masalah awal**: sebelum soal ini, seluruh node bisa menyambung ke TCP 5000/5001 Balthasar tanpa pembatasan. Port yang seharusnya menjadi brankas data Geofront justru terbuka untuk siapa saja, termasuk Melchior yang berada di switch yang sama.
- **Yang diminta**: kedua port hanya boleh diakses Casper dan keempat Pilot; sumber lain ditolak seketika, bukan timeout; layanan lain dan koneksi keluar Balthasar tetap normal.
- **Yang harus dilakukan**: membatasi port di **Balthasar sendiri**, bukan di router. Trafik antara Balthasar dan Melchior berada di satu segmen switch sehingga tidak pernah melewati router, rule di Fuyutsuki tidak akan pernah melihat paket itu.
- **Output yang diharapkan**: `nc` dari Unit-01 ke port 5000 dan 5001 berhasil, `nc` dari Lilith dan Melchior langsung gagal (`Connection refused`), dan Balthasar tetap bisa ping internet.

**Konfigurasi**: [`soal13.sh`](Script/Soal_13/Magi-Balthasar/soal13.sh) di Magi-Balthasar

```bash
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A INPUT -s 192.228.4.58  -p tcp -m multiport --dports 5000,5001 -j ACCEPT   # Casper
iptables -A INPUT -s 192.228.4.66  -p tcp -m multiport --dports 5000,5001 -j ACCEPT   # Unit-01
iptables -A INPUT -s 192.228.4.67  -p tcp -m multiport --dports 5000,5001 -j ACCEPT   # Unit-02
iptables -A INPUT -s 192.228.4.68  -p tcp -m multiport --dports 5000,5001 -j ACCEPT   # Unit-00
iptables -A INPUT -s 192.228.3.130 -p tcp -m multiport --dports 5000,5001 -j ACCEPT   # Sachiel
iptables -A INPUT -p tcp -m multiport --dports 5000,5001 -j REJECT --reject-with tcp-reset
```

**Kronologi**
1. **Kondisi awal**: port 5000 dan 5001 Balthasar menjawab siapa pun. Dari Unit-01, Lilith, maupun Melchior, `nc` langsung tersambung tanpa hambatan.
2. **Yang harus diperbaiki**: hanya Casper dan empat Pilot yang boleh masuk ke dua port itu, dan penolakan harus terasa seketika di sisi klien.
3. **Cara kami memperbaikinya**: langkah pertama menentukan letak rule. Karena Balthasar dan Melchior berbagi satu switch, paket di antara keduanya tidak pernah naik ke router, sehingga pembatasan dipasang di chain INPUT Balthasar sendiri. Susunan chain dibuat berlapis: rule `ESTABLISHED,RELATED` paling atas agar balasan koneksi yang dibuat Balthasar (ping, `apt`) tetap masuk, lalu lima rule `ACCEPT` untuk alamat Casper dan keempat Pilot pada kedua port, dan terakhir satu rule `REJECT --reject-with tcp-reset` untuk semua sumber lain. Policy INPUT sengaja dibiarkan `ACCEPT` supaya port lain dan trafik lain tidak ikut terpengaruh.

4. **Hasil akhir: pengujian dari Pilot.** Pengujian pertama dijalankan dari Unit-01, yang termasuk kelompok Pilot sehingga seharusnya lolos. Kedua port menjawab dan `nc` selesai tanpa hambatan:

![Soal 13, verify13 di Unit-01: nc ke port 5000 dan 5001 berhasil](Asset/13.1.png)

Kedua baris `[PASS]` menandakan koneksi benar-benar terbentuk, bukan sekadar tidak ditolak. Inilah bentuk "boleh masuk" yang diminta soal.

5. **Hasil akhir: pengujian dari luar.** Pengujian berikutnya dijalankan dari Lilith, yang bukan Casper maupun Pilot. Kali ini kedua port harus menolak, dan yang penting penolakannya harus terasa seketika:

![Soal 13, verify13 di Lilith: nc ke port 5000 dan 5001 ditolak seketika](Asset/13.2.png)

Keterangan **DITOLAK SEKETIKA (0 detik)** adalah bukti kuncinya. Angka nol detik berarti klien menerima RST dari rule `REJECT`, bukan menunggu sampai batas waktu `nc` habis seperti yang terjadi kalau port dibiarkan `DROP`. Pengujian yang sama di Melchior, tetangga satu switch, memberi hasil identik, membuktikan rule bekerja tanpa bergantung pada router. Sebagai penutup, `ping -c2 8.8.8.8` di Balthasar tetap berhasil, jadi layanan keluar tidak ikut terganggu.

**Penjelasan**
- **Kenapa rule dipasang di Balthasar, bukan di router.** Firewall hanya melihat paket yang melewatinya. Trafik Balthasar–Melchior berjalan di satu segmen switch (layer 2), jadi satu-satunya titik yang bisa memutuskan adalah host tujuannya sendiri.
- **Kenapa `REJECT --reject-with tcp-reset`, bukan `DROP`.** `DROP` membuang paket tanpa memberi kabar sehingga klien menunggu sampai timeout, persis kondisi yang dilarang soal. `REJECT` mengirim RST sehingga `nc` langsung melaporkan `Connection refused` dalam hitungan milidetik.
- **Kenapa urutannya `ESTABLISHED` lalu whitelist lalu `REJECT`.** `ESTABLISHED,RELATED` harus di atas agar balasan koneksi yang diprakarsai Balthasar tetap diterima; whitelist harus di atas `REJECT` agar Casper dan Pilot tidak ikut tertolak; `REJECT` diletakkan terakhir sebagai penangkap semua sumber lain.
- **Kenapa policy INPUT tetap `ACCEPT`.** Yang dibatasi hanya dua port. Dengan policy `ACCEPT`, layanan lain di Balthasar dan trafik antar-node tetap berjalan seperti sebelumnya.

## Soal 14: Jam kunjungan sang pinguin

**Soal**
Pen-Pen, penguin milik Misato, menyimpan sesuatu yang membuat banyak pihak penasaran. Ia hanya boleh dihubungi sesuai jadwal: **Pilot** (Unit-01/02/00, Sachiel) pukul **08.00–16.00 WIB hanya Senin–Jumat**; **Staf Geofront** (Lilith, Adam) pukul **17.00–23.00 WIB setiap hari**; **Terduga Dummy System** (Entry-Plug, Dummy-Plug, Spy) **tidak pernah** boleh; **Lainnya bebas**. Jadwal berlaku untuk ping maupun TCP 80, dari mana pun asalnya. Jam komputer tidak boleh diubah, dan jadwal harus disimpan sebagai variabel di awal script Pen-Pen: `PILOT_START`, `PILOT_STOP`, `PILOT_DAYS`, `STAF_START`, `STAF_STOP`.

**Masalah awal dan yang diminta**
- **Masalah awal**: Pen-Pen menjawab ping dan TCP 80 dari siapa saja, kapan saja. Tidak ada pemisahan antara Pilot yang hanya boleh datang pada jam kerja, Staf yang datang malam, dan Dummy System yang seharusnya tidak pernah diterima.
- **Yang diminta**: pembatasan berbasis waktu dan hari per kelompok pengirim, tanpa menyentuh jam sistem.
- **Yang harus dilakukan**: menerapkan modul `-m time` pada chain INPUT Pen-Pen, dengan jadwal WIB sebagai variabel di awal script lalu dikonversi ke UTC di dalam script.
- **Output yang diharapkan**: dua kondisi pengujian, saat variabel jadwal dibuat cocok dengan jam berjalan, lalu saat dibuat tidak cocok, dengan hasil ping dari Unit-01, Lilith, dan Spy pada masing-masing kondisi.

**Konfigurasi**: [`soal14.sh`](Script/Soal_14/Pen-Pen/soal14.sh) di Pen-Pen

```bash
# jadwal WIB sebagai variabel; dikonversi otomatis ke UTC (−7) untuk -m time --utc
PILOT_START="08:00"; PILOT_STOP="16:00"
PILOT_DAYS="Mon,Tue,Wed,Thu,Fri"
STAF_START="17:00";  STAF_STOP="23:00"

iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
# Dummy System: selalu ditolak (tidak melewati jadwal)
iptables -A INPUT -s $ENTRY  -p icmp --icmp-type echo-request -j REJECT
iptables -A INPUT -s $ENTRY  -p tcp --dport 80 -j REJECT --reject-with tcp-reset
# window Pilot (Senin-Jumat): ping & TCP 80
iptables -A INPUT -m time --utc --timestart $P_START --timestop $P_STOP \
  --weekdays $PILOT_DAYS -s $UNIT01 -p icmp --icmp-type echo-request -j ACCEPT
iptables -A INPUT -m time --utc --timestart $P_START --timestop $P_STOP \
  --weekdays $PILOT_DAYS -s $UNIT01 -p tcp --dport 80 -j ACCEPT
# window Staf (setiap hari)
iptables -A INPUT -m time --utc --timestart $S_START --timestop $S_STOP \
  -s "$LILITH" -p icmp --icmp-type echo-request -j ACCEPT
# Pilot/Staf di luar jamnya:
iptables -A INPUT -s "$UNIT01" -p icmp --icmp-type echo-request -j REJECT
```

**Kronologi**
1. **Kondisi awal**: ping dan TCP 80 ke Pen-Pen dilayani siapa pun. Belum ada pembeda antara Pilot, Staf, dan Dummy System, sehingga jadwal kunjungan sama sekali tidak berlaku.
2. **Yang harus diperbaiki**: membatasi akses per kelompok berdasarkan jam dan hari, sementara jam komputer harus tetap seperti apa adanya. Ini memaksa kami mencari cara agar jadwal WIB bisa dipakai tanpa menyentuh jam sistem.
3. **Cara kami memperbaikinya**: modul `-m time` pada iptables membaca jam dalam UTC, tujuh jam lebih lambat dari WIB. Karena jam komputer tidak boleh diubah, jadwal ditulis dalam WIB sebagai variabel di awal script, lalu dikonversi ke UTC dengan fungsi kecil `wib2utc` (termasuk penanganan bila hasil konversi melewati tengah malam). Susunan chain INPUT dibuat berlapis sesuai prioritas: `ESTABLISHED,RELATED` paling atas agar balasan koneksi yang dibuat Pen-Pen tetap masuk, lalu penolakan mutlak untuk Terduga Dummy System tanpa melihat jam, kemudian dua jendela waktu, Pilot dengan `--weekdays` Senin sampai Jumat, Staf tanpa `--weekdays` sehingga berlaku setiap hari, dan terakhir penolakan untuk Pilot maupun Staf yang datang di luar jendelanya. Kelompok "Lainnya" sengaja tidak diberi rule apa pun, sehingga tetap bebas sesuai policy `ACCEPT`. Chain INPUT dibangun ulang setiap script dijalankan agar pengujian jadwal cukup dilakukan dengan mengubah variabel.

Saat dijalankan, script mencetak dulu kedua bentuk jadwal supaya mudah diperiksa: nilai WIB yang ditulis manusia, dan padanan UTC yang benar-benar dipakai kernel.

![Soal 14, soal14.sh di Pen-Pen: jadwal WIB dikonversi ke UTC dan rule terpasang](Asset/14.1.png)

Terlihat jadwal Pilot `08:00–16:00` menjadi `01:00–09:00` UTC, dan Staf `17:00–23:00` menjadi `10:00–16:00` UTC. Selisihnya tepat tujuh jam, sesuai aturan soal.

4. **Hasil akhir: chain yang terbentuk.** Setelah rule terpasang, isi chain INPUT menunjukkan lapisan yang direncanakan: jendela waktu untuk Pilot dan Staf di bagian atas, lalu baris `REJECT` untuk keduanya di luar jam.

![Soal 14, rule REJECT untuk Pilot/Staf di luar jam (iptables -L INPUT)](Asset/14.2.png)

Yang penting di sini adalah urutannya, bukan sekadar keberadaan rule: `REJECT` berada setelah jendela waktu, sehingga saat berada di dalam jendela, paket sudah diterima lebih dulu dan tidak pernah mencapai penolakan.

5. **Hasil akhir: pengujian dari Staf.** Lilith termasuk Staf Geofront dengan jendela `17.00–23.00 WIB`. Pengujian dijalankan ketika jam berjalan di luar jendela itu, sehingga hasil yang benar adalah penolakan:

![Soal 14, verify14 di Lilith: Staf ditolak karena di luar jam](Asset/14.3.png)

Baris `[PASS] Staf Geofront: ping DITOLAK, sesuai jadwal` menunjukkan keputusan rule mengikuti jam sebenarnya. Baris waktu di atasnya (`UTC=... | WIB=... | hari=...`) memperlihatkan dasar perhitungannya, sehingga hasilnya bisa diverifikasi ulang kapan saja.

6. **Hasil akhir: pengujian dari Dummy System.** Spy termasuk Terduga Dummy System yang tidak punya jadwal sama sekali. Hasilnya harus selalu penolakan, jam berapa pun pengujian dilakukan:

![Soal 14, verify14 di Spy: Terduga Dummy System selalu ditolak](Asset/14.4.png)

`[PASS] Terduga Dummy System (selalu ditolak): ping DITOLAK, sesuai jadwal` menegaskan kelompok ini tidak pernah dilayani. Sebagai pembanding, ketika variabel jadwal diubah agar cocok dengan jam berjalan, Pilot dan Staf justru diterima sementara Spy tetap ditolak, membuktikan pembatasan benar-benar mengikuti jadwal, bukan sekadar memblokir semua.

**Penjelasan**
- **Kenapa jadwal ditulis WIB lalu dikonversi, bukan jam komputer yang diubah.** Soal melarang mengubah jam sistem. Modul `-m time` sendiri bekerja pada UTC, jadi konversi dilakukan sekali di dalam script, jadwal tetap mudah dibaca dalam WIB, sedangkan rule memakai nilai UTC yang benar.
- **Kenapa `--utc` dipakai eksplisit.** Tanpa penanda itu, hasil pembacaan waktu bergantung pada zona waktu kernel container, yang bisa berbeda antar-node. `--utc` membuat perilaku rule konsisten.
- **Kenapa penolakan Dummy System diletakkan di atas jendela waktu.** Kelompok ini tidak punya jadwal sama sekali, sehingga harus ditolak sebelum aturan waktu dievaluasi. Kalau diletakkan di bawah, ia bisa lolos ketika kebetulan berada dalam jendela Pilot atau Staf.
- **Kenapa `--weekdays` hanya ada pada Pilot.** Jadwal Staf berlaku setiap hari, sehingga `--weekdays` justru akan mempersempit aturan yang seharusnya berlaku penuh.
- **Kenapa "Lainnya" tidak diberi rule.** Policy INPUT tetap `ACCEPT`, jadi kelompok yang tidak disebut soal tidak perlu aturan khusus, cukup tidak dibuatkan rule.

## Soal 15: Banjir ping di pusat komando

**Soal**
Instrumentality makin dekat dan semua pihak berebut mem-ping Tokyo3-Core. Banjir ping bisa melumpuhkan pusat komando, jadi Tokyo3-Core hanya boleh menjawab **maksimal 5 ping per detik** dan kelebihannya dibuang. Aturan ini tidak boleh mengganggu ping di bawah batas, tidak boleh membatasi ping yang dikirim Tokyo3-Core sendiri, dan harus benar-benar mengenai paket yang dituju.

**Masalah awal dan yang diminta**
- **Masalah awal**: Tokyo3-Core menjawab ping sebanyak apa pun yang datang. Satu pengirim dengan interval kecil bisa membanjiri CPU dan jalur masuknya tanpa hambatan.
- **Yang diminta**: pembatasan laju pada ping yang **masuk**, kelebihan paket dibuang, tanpa mengganggu trafik normal dan tanpa memengaruhi ping yang keluar dari Tokyo3-Core.
- **Yang harus dilakukan**: memasang modul `-m limit` pada ICMP echo-request di chain INPUT Tokyo3-Core, dengan rule pembuangan di bawahnya.
- **Output yang diharapkan**: ping rapat kehilangan sebagian paket, counter rule pembuangan naik, dan ping biasa tetap berhasil seluruhnya.

**Konfigurasi**: [`soal15.sh`](Script/Soal_15/Tokyo3-Core/soal15.sh) di Tokyo3-Core

```bash
iptables -F INPUT
# 1) ping masuk di bawah batas -> lolos (maks 5/dtk, burst 5)
iptables -A INPUT -p icmp --icmp-type 8 -m limit --limit 5/sec --limit-burst 5 -j ACCEPT
# 2) kelebihan ping masuk -> dibuang
iptables -A INPUT -p icmp --icmp-type 8 -j DROP
# 3) balasan koneksi yang sudah ada tetap masuk, DI BAWAH rule ping
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
```

**Kronologi**
1. **Kondisi awal**: ping ke Tokyo3-Core dilayani tanpa batas. Setiap echo-request dijawab, berapa pun laju kedatangannya.
2. **Yang harus diperbaiki**: laju ping masuk dibatasi lima paket per detik, kelebihannya dibuang, sementara ping di bawah batas dan ping keluar tetap normal.
3. **Cara kami memperbaikinya**: percobaan pertama memasang `ESTABLISHED,RELATED` di atas lalu rule limit di bawahnya. Hasilnya gagal, pengujian `ping -i 0.1 -c50` tetap lolos 50 dari 50 paket. Penyebabnya conntrack: kernel menganggap echo-request lanjutan dalam satu sesi ping sebagai bagian koneksi yang sudah `ESTABLISHED`, sehingga paket itu diterima rule pertama dan rule limit tidak pernah dievaluasi. Perbaikannya membalik urutan, rule limit dan rule `DROP` diletakkan **di atas** `ESTABLISHED,RELATED`. Dengan begitu setiap echo-request melewati pemeriksaan laju lebih dulu, dan `ESTABLISHED` hanya dipakai balasan koneksi lain. Script juga memeriksa apakah modul `-m limit` benar-benar terpasang, dan menyediakan fallback `-m recent` bila modul itu tidak tersedia di kernel.

![Soal 15, soal15.sh di Tokyo3-Core: mode limit terpasang dan counter chain INPUT](Asset/15.1.png)

Keluaran `MODE terpasang : limit` memastikan jalur yang dipakai adalah modul limit, bukan fallback. Baris counter di bawahnya memperlihatkan rule `ACCEPT` dengan `avg 5/sec burst 5` dan rule `DROP` tepat di bawahnya.

4. **Hasil akhir: pengujian dari Lilith.** `verify15.sh` menjalankan dua uji sekaligus: ping rapat untuk memancing pembatasan, lalu tiga ping biasa berjeda tiga detik untuk memastikan trafik normal tidak ikut terganggu.

![Soal 15, verify15 di Lilith: 50 kirim / 30 terima / 20 hilang](Asset/15.2.png)

Hasil ping rapat tertulis `kirim=50 terima=30 hilang=20`, sekitar 40% paket dibuang, sesuai perhitungan sepuluh paket per detik melawan kapasitas lima per detik. Ketiga ping biasa tetap berhasil, jadi pembatasan hanya menyentuh laju tinggi.

5. **Hasil akhir: pengujian manual.** Untuk memastikan angka tadi bukan kebetulan alat uji, ping rapat dijalankan langsung dari terminal Lilith:

![Soal 15, ping -i 0.1 -c50 manual: paket sebagian hilang](Asset/15.3.png)

Terlihat nomor `icmp_seq` yang melompat, 1, 2, 3, lalu 11, 13, 15, dan seterusnya. Lompatan itu adalah paket yang dibuang rule `DROP`: ping tetap mengirim setiap 0,1 detik, tetapi hanya sebagian yang dijawab.

6. **Hasil akhir: counter rule.** Bukti terakhir diambil di sisi Tokyo3-Core, karena angka di klien hanya menunjukkan gejala. Counter rule memperlihatkan kerja rule secara langsung:

![Soal 15, counter15.sh: ACCEPT(limit)=96, DROP=60](Asset/15.4.png)

Rule `ACCEPT` ber-`limit` mencatat 96 paket (akumulasi beberapa kali pengujian), sedangkan rule `DROP` mencatat 60 paket. Angka pada baris `DROP` inilah yang naik setiap kali ping rapat dijalankan, membuktikan paket yang hilang di sisi klien memang dibuang oleh rule kita dan bukan hilang di jalur.

**Penjelasan**
- **Kenapa rule limit harus di atas `ESTABLISHED`.** Conntrack menandai echo-request lanjutan dalam satu sesi ping sebagai `ESTABLISHED`. Kalau rule `ESTABLISHED,RELATED` diletakkan lebih dulu, semua paket itu diterima sebelum rule limit sempat dievaluasi, inilah yang membuat percobaan pertama gagal total.
- **Kenapa hanya `echo-request`.** Rule menyasar ICMP tipe 8, yaitu ping yang **masuk** ke Tokyo3-Core. Balasan ping yang dikirim Tokyo3-Core sendiri adalah `echo-reply` (tipe 0), sehingga tidak pernah dicocokkan dan ping keluar tetap bebas.
- **Kenapa `--limit-burst 5`.** Bucket diisi lima token di awal, lalu ditambah lima token per detik. Burst membuat ping biasa berjeda wajar selalu punya token tersedia, sedangkan banjir paket cepat menghabiskannya.
- **Kenapa ping biasa tetap aman.** Jeda tiga detik jauh lebih lambat daripada kapasitas lima paket per detik, jadi bucket selalu terisi penuh sebelum paket berikutnya datang.

## Soal 16: Pencuri yang mencoba setiap pintu

**Soal**
Dari Switch-Lab, Dummy-Plug mengetuk port sensitif Tokyo3-Core satu per satu seperti pencuri. Setiap koneksi TCP dari **Dummy-Plug** ke port **22, 23, dan 3306** harus **dicatat di log** dengan prefix huruf besar `SCAN-NERV:` lalu **ditolak seketika**. Port 80 dan 8080 tetap bisa diakses, dan klien lain tidak boleh terganggu. Counter rule pencatatan harus ditunjukkan karena log kernel sering tidak terlihat di dalam container.

**Masalah awal dan yang diminta**
- **Masalah awal**: percobaan menyambung ke port sensitif tidak meninggalkan jejak apa pun. Siapa pun bisa mengetuk port 22, 23, atau 3306 berulang kali tanpa tercatat.
- **Yang diminta**: setiap percobaan dari Dummy-Plug tercatat dengan penanda yang mudah dicari, lalu koneksinya diputus seketika; layanan normal dan klien lain tetap aman.
- **Yang harus dilakukan**: memasang pasangan rule `LOG` dan `REJECT` per port, dengan sumber dibatasi ke Dummy-Plug saja.
- **Output yang diharapkan**: `nc` dari Dummy-Plug ke ketiga port gagal seketika, `nc` ke port 80 dan 8080 tetap berhasil, dan counter rule pencatatan bertambah.

**Konfigurasi**: [`soal16.sh`](Script/Soal_16/Tokyo3-Core/soal16.sh) di Tokyo3-Core

```bash
for p in 22 23 3306; do
  iptables -A INPUT -s 192.228.4.51 -p tcp --dport $p \
      -j LOG --log-prefix "SCAN-NERV:" --log-level 4
  iptables -A INPUT -s 192.228.4.51 -p tcp --dport $p \
      -j REJECT --reject-with tcp-reset
done
```

**Kronologi**
1. **Kondisi awal**: port 22, 23, dan 3306 Tokyo3-Core tidak menjawab, tetapi juga tidak meninggalkan catatan. Tidak ada cara mengetahui bahwa Dummy-Plug sudah mencoba membuka pintu-pintu itu.
2. **Yang harus diperbaiki**: percobaan dari Dummy-Plug harus tercatat sekaligus ditolak cepat, tanpa mengganggu layanan 80/8080 dan tanpa menyentuh klien lain.
3. **Cara kami memperbaikinya**: setiap port mendapat dua rule berurutan. Rule pertama `LOG` dengan prefix `SCAN-NERV:` mencatat paket, rule kedua `REJECT --reject-with tcp-reset` memutus koneksi. Urutan ini penting karena `LOG` tidak menghentikan paket, pencatatan terjadi lebih dulu, lalu paket diteruskan ke rule berikutnya; kalau `REJECT` diletakkan di atas, paket sudah mati sebelum sempat dicatat. Kedua rule dibatasi `-s 192.228.4.51` sehingga hanya Dummy-Plug yang terkena. Script ini sengaja **tidak** mengosongkan chain INPUT agar rule pembatasan ping dari Soal 15 tetap utuh.

![Soal 16, soal16.sh di Tokyo3-Core: rule LOG dan REJECT per port](Asset/16.1.png)

Terlihat enam rule baru, pasangan `LOG`/`REJECT` untuk port 22, 23, dan 3306, semuanya bersumber `192.228.4.51`, sementara rule ping dari soal sebelumnya masih berada di atasnya.

4. **Hasil akhir: pengujian dari Dummy-Plug.** `verify16.sh` menguji kelima port: tiga yang sensitif harus gagal, dua yang melayani harus tetap jalan.

![Soal 16, verify16 di Dummy-Plug: 22/23/3306 ditolak, 80/8080 tetap jalan](Asset/16.2.png)

Ketiga port sensitif memberi `DITOLAK SEKETIKA (0s, refused)`, sedangkan port 80 menjawab `Welcome to Tokyo3-Core` dan port 8080 menjawab `syifa imutz`. Ini membuktikan pembatasan menyasar port yang benar dan tidak merusak layanan yang seharusnya terbuka.

5. **Hasil akhir: counter rule pencatatan.** Karena log kernel sering tidak terbaca dari dalam container, bukti pencatatan diambil dari counter rule:

![Soal 16, counter16.sh: counter SCAN-NERV naik 1 pkts per port](Asset/16.3.png)

Setiap pasangan rule mencatat `1 pkts 60 bytes`. Angka itu naik tepat satu untuk setiap ketukan Dummy-Plug, jadi pencatatan memang terjadi meskipun isi log-nya tidak terlihat di layar.

**Penjelasan**
- **Kenapa `LOG` diletakkan sebelum `REJECT`.** Target `LOG` hanya mencatat lalu mengembalikan paket ke rantai untuk diperiksa rule berikutnya. Kalau urutannya dibalik, paket dibuang lebih dulu dan tidak ada yang tercatat.
- **Kenapa sumber dibatasi satu alamat.** Rule mencocokkan `-s 192.228.4.51` sehingga hanya Dummy-Plug yang kena. Klien lain yang sah tidak pernah mencapai rule ini dan aksesnya tidak berubah.
- **Kenapa memakai `REJECT --reject-with tcp-reset`.** Penolakan harus terasa seketika, bukan menggantung. RST membuat `nc` langsung melaporkan `refused` dalam hitungan milidetik.
- **Kenapa counter dijadikan bukti utama.** Di dalam container, pesan kernel sering tidak sampai ke `dmesg` maupun `/var/log/kern.log`. Counter rule memberi angka yang bisa dibaca langsung dan naik satu per percobaan.

## Soal 17: Sihir hitam di jalur paket

**Soal**
Ritsuko menemukan bahwa paket dari Casper ke Zeruel tidak pernah sampai ke Zeruel, karena ada router yang diam-diam mengalihkannya. Petunjuknya: *"cari saja router yang menjadi gateway Switch-Terminal."* Tugas kami meniru router itu, di **Fuyutsuki**, setiap koneksi **TCP** dari **Magi-Casper** ke **Zeruel** harus sampai ke **Pen-Pen**. Casper tidak boleh menyadarinya: balasan yang diterimanya tetap terlihat datang dari Zeruel. **Ping tidak dialihkan.** Listener port 9000 dinyalakan di Pen-Pen dan Zeruel, lalu dari Casper dikirim pesan ke IP Zeruel port 9000; pesan itu harus muncul di Pen-Pen, bukan di Zeruel. Tabel conntrack di Fuyutsuki juga harus ditunjukkan.

**Masalah awal dan yang diminta**
- **Masalah awal**: paket TCP Casper menuju Zeruel menghilang di tengah jalan tanpa pesan kesalahan. Casper merasa koneksinya normal, tetapi Zeruel tidak pernah menerima apa pun.
- **Yang diminta**: pengalihan transparan di sisi router, tujuan diubah, tetapi kedua ujung tetap merasa sedang berbicara satu sama lain; hanya TCP yang dialihkan, ICMP dibiarkan.
- **Yang harus dilakukan**: DNAT di chain PREROUTING Fuyutsuki, listener 9000 di dua node tujuan, lalu pembuktian lewat isi log dan tabel conntrack.
- **Output yang diharapkan**: pesan tercatat di Pen-Pen dan log Zeruel tetap kosong, ping Casper ke Zeruel tetap berhasil, serta conntrack memperlihatkan pasangan koneksi asli dan hasil terjemahannya.

**Konfigurasi**: [`soal17.sh`](Script/Soal_17/Fuyutsuki/soal17.sh) di Fuyutsuki

```bash
iptables -t nat -C PREROUTING -s 192.228.4.58 -d 192.228.4.82 -p tcp \
    -j DNAT --to-destination 192.228.3.194 2>/dev/null \
  || iptables -t nat -A PREROUTING -s 192.228.4.58 -d 192.228.4.82 -p tcp \
    -j DNAT --to-destination 192.228.3.194
```

**Kronologi**
1. **Kondisi awal**: Casper mengirim TCP ke Zeruel dan koneksinya tampak berhasil, tetapi Zeruel tidak menerima data. Tidak ada RST dan tidak ada pesan error, ciri khas paket yang dibelokkan di tengah jalur, bukan ditolak.
2. **Yang harus diperbaiki**: paket harus dibelokkan ke Pen-Pen tanpa mengubah persepsi kedua ujung. Casper tetap mengira bicara dengan Zeruel, dan Pen-Pen tetap melayani seolah dirinya Zeruel.
3. **Cara kami memperbaikinya**: pengalihan dilakukan dengan DNAT pada chain PREROUTING di Fuyutsuki, gateway Switch-Terminal sekaligus jalur keluar Casper. PREROUTING dipilih karena perubahan tujuan harus terjadi **sebelum** keputusan routing, sehingga paket langsung diarahkan ke jalur Pen-Pen. Rule dibatasi `-p tcp` agar ICMP tidak ikut dialihkan. Transparansi di sisi Casper muncul dari conntrack: saat balasan Pen-Pen melewati Fuyutsuki, conntrack menulis ulang alamat sumbernya menjadi alamat Zeruel, sehingga Casper melihat balasan dari Zeruel. Sebelum menjalankan rule, script juga memperbaiki `/etc/resolv.conf` yang kosong di Fuyutsuki, tanpa itu `apt-get` menggantung dan pemasangan paket `conntrack` gagal.

![Soal 17, soal17.sh di Fuyutsuki: DNAT terpasang dan jalur ke Pen-Pen tersedia](Asset/17.1.png)

Terlihat rule DNAT untuk pasangan Casper–Zeruel menuju `192.228.3.194`, dan baris `[OK] jalur ke Pen-Pen (.194) jalan` sebagai pemeriksaan bahwa tujuan baru memang bisa dicapai. Pemasangan paket `conntrack` gagal karena jaringan lambat, sehingga script otomatis beralih membaca `/proc/net/nf_conntrack`, hasilnya sama.

4. **Hasil akhir: pesan tidak sampai ke Zeruel.** Listener port 9000 dinyalakan di Pen-Pen dan Zeruel, lalu pesan dikirim dari Casper ke IP Zeruel. Di sisi Zeruel, log penerima tetap kosong:

![Soal 17, listener 9000 di Zeruel: log penerima tetap kosong](Asset/17.2.png)

`cat /root/terima-9000.log` tidak mengeluarkan isi apa pun, padahal Casper mengirim tepat ke alamat Zeruel. Pesan yang sama justru muncul di console Pen-Pen. Di sinilah pengalihan terbukti: tujuan yang ditulis Casper dan tujuan yang benar-benar menerima berbeda.

5. **Hasil akhir: tabel conntrack dan counter DNAT.** Bukti terakhir diambil dari sisi router yang melakukan pengalihan:

![Soal 17, conntrack17.sh di Fuyutsuki: counter rule DNAT naik](Asset/17.3.png)

Bagian conntrack tampil kosong karena koneksi `nc` sudah selesai dan entrinya sudah kedaluwarsa sebelum pemeriksaan dijalankan, sifat entri conntrack memang sementara. Yang menetap adalah counter rule: `1 pkts 60 bytes` pada baris DNAT. Satu paket itu adalah SYN pertama dari Casper, bukti bahwa paket benar-benar melewati rule pengalihan dan diteruskan ke Pen-Pen.

**Penjelasan**
- **Kenapa DNAT di PREROUTING.** PREROUTING berjalan sebelum router memutuskan ke interface mana paket dikirim. Dengan mengubah tujuan di titik itu, paket langsung dirutekan ke Pen-Pen, seolah memang dikirim ke sana sejak awal.
- **Kenapa Casper tidak menyadarinya.** Conntrack menyimpan pasangan koneksi asli dan hasil terjemahannya. Saat balasan Pen-Pen lewat Fuyutsuki, alamat sumbernya ditulis ulang menjadi alamat Zeruel, sehingga di sisi Casper percakapan tampak normal.
- **Kenapa hanya TCP.** Rule dibatasi `-p tcp`, sehingga ICMP tidak pernah masuk perhitungan. Ping Casper ke Zeruel tetap berjalan langsung dan dijawab oleh Zeruel yang sebenarnya.
- **Kenapa buktinya counter, bukan isi conntrack.** Entri conntrack hanya hidup selama koneksi berlangsung; setelah `nc` selesai, entrinya cepat hilang. Counter rule tidak pernah hilang, jadi ia yang dipakai sebagai bukti pengalihan pernah terjadi.

## Soal 18: Gerbang Monolith dan Radar

**Soal**
Monolith dan Radar menyimpan rahasia terbesar NERV dan Shigeru menjaganya tanpa kompromi. Aturan dipasang di **Shigeru**: node di **dalam** zona boleh memulai koneksi ke mana saja dan balasannya tetap sampai, sedangkan node di **luar** zona tidak boleh memulai koneksi ke dalam zona. Satu pengecualian: **ping dari subnet Terminal boleh masuk**. Penolakan harus berdasarkan **arah datangnya**, semua yang datang dari sisi Shigeru yang menghadap Gendo, dan **tidak boleh menuliskan subnet luar satu per satu**, supaya subnet baru otomatis ikut terblokir. Bukti: ping Casper ke Zeruel berhasil, ping Lilith ke Zeruel gagal.

**Masalah awal dan yang diminta**
- **Masalah awal**: zona Monolith dan Radar terbuka dari mana saja. Tidak ada pembeda antara node di dalam zona dan node di luar zona.
- **Yang diminta**: pembatasan satu arah, zona boleh keluar, tetapi pihak luar tidak boleh masuk, kecuali ping dari Terminal.
- **Yang harus dilakukan**: rule di chain FORWARD Shigeru yang mencocokkan **interface asal** (sisi menghadap Gendo) dan alamat tujuan zona, bukan daftar alamat sumber.
- **Output yang diharapkan**: ping Casper ke Zeruel berhasil, ping Lilith ke Zeruel gagal, dan node zona tetap bebas keluar.

**Konfigurasi**: [`soal18.sh`](Script/Soal_18/Shigeru/soal18.sh) di Shigeru

```bash
iptables -F FORWARD
iptables -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A FORWARD -i eth0 -s 192.228.4.56/29 -p icmp -j ACCEPT
iptables -A FORWARD -i eth0 -d 192.228.4.80/29 -j REJECT
iptables -A FORWARD -i eth0 -d 192.228.4.88/29 -j REJECT
```

**Kronologi**
1. **Kondisi awal**: semua node bisa memulai koneksi ke Monolith maupun Radar. Shigeru hanya meneruskan paket tanpa memeriksa arah datangnya.
2. **Yang harus diperbaiki**: koneksi **baru** dari luar menuju zona harus ditolak, sementara koneksi yang dimulai zona dan balasannya tetap berjalan, dan ping dari Terminal tetap diizinkan.
3. **Cara kami memperbaikinya**: kunci penyelesaiannya adalah mencocokkan **interface**, bukan alamat sumber. Shigeru punya `eth0` yang menghadap Gendo, semua trafik dari dunia luar masuk lewat sana. Dengan rule `-i eth0` ditambah alamat tujuan zona, satu rule menangkap seluruh subnet luar yang ada sekarang maupun yang ditambahkan kemudian, tanpa perlu diperbarui. Urutan chain disusun: `ESTABLISHED,RELATED` paling atas agar balasan koneksi yang dimulai zona tetap masuk, lalu pengecualian `-i eth0 -s 192.228.4.56/29 -p icmp` untuk ping Terminal, dan terakhir dua rule `REJECT` menuju subnet Monolith dan Radar. Script juga memeriksa bahwa rule pengecualian benar-benar berada di atas rule penolakan.

![Soal 18, soal18.sh di Shigeru: ESTABLISHED, pengecualian Terminal, lalu REJECT zona](Asset/18.1.png)

Terlihat urutan yang direncanakan: `ACCEPT` untuk `ESTABLISHED,RELATED`, `ACCEPT` untuk ICMP dari subnet Terminal pada `eth0`, lalu dua rule `REJECT` menuju `192.228.4.80/29` (Monolith) dan `192.228.4.88/29` (Radar).

4. **Hasil akhir: ping dari Terminal.** Casper berada di subnet Terminal, satu-satunya kelompok yang diizinkan menembus gerbang lewat ICMP.

![Soal 18, verify18 di Magi-Casper: ping Zeruel berhasil lewat pengecualian Terminal](Asset/18.2.png)

`[PASS] ping Casper (Terminal) -> Zeruel (zona): harus lolos` dengan keterangan berhasil. Ini memastikan pengecualian bekerja dan tidak tertimpa rule penolakan di bawahnya.

5. **Hasil akhir: ping dari luar zona.** Lilith bukan bagian dari Terminal, sehingga ping-nya ke Zeruel harus ditolak:

![Soal 18, verify18 di Lilith: ping Zeruel ditolak gerbang](Asset/18.3.png)

`[PASS] ping Lilith (luar zona) -> Zeruel: harus DITOLAK gerbang` dengan keterangan gagal/ditolak. Balasan yang diterima Lilith adalah ICMP unreachable dari Shigeru, tanda paketnya berhenti di gerbang, bukan hilang di jalan.

6. **Hasil akhir: zona tetap bebas keluar.** Sisi sebaliknya juga harus dibuktikan: node di dalam zona masih boleh memulai koneksi ke luar.

![Soal 18, verify18 di Zeruel: ping Lilith berhasil, zona bebas keluar](Asset/18.4.png)

`[PASS] ping Zeruel (zona) -> Lilith: harus lolos (zona keluar bebas)` dengan keterangan berhasil. Gabungan ketiga hasil ini menunjukkan gerbang benar-benar satu arah: keluar bebas, masuk tertutup, kecuali jalur ping dari Terminal.

**Penjelasan**
- **Kenapa mencocokkan interface, bukan alamat sumber.** Kalau subnet luar ditulis satu per satu, setiap subnet baru akan lolos sampai rule-nya ditambahkan. Dengan `-i eth0`, seluruh trafik dari sisi Gendo otomatis terkena aturan yang sama.
- **Kenapa `ESTABLISHED,RELATED` di paling atas.** Zona harus tetap bisa memulai koneksi keluar. Balasan dari luar masuk sebagai paket `ESTABLISHED`, sehingga rule ini yang menyelamatkannya sebelum rule penolakan sempat dievaluasi.
- **Kenapa pengecualian Terminal harus di atas `REJECT`.** Iptables berhenti pada rule pertama yang cocok. Kalau `REJECT` lebih dulu, ping Terminal akan ditolak sebelum pengecualiannya terbaca.
- **Kenapa `REJECT`, bukan `DROP`.** Dengan `REJECT`, pengirim menerima ICMP unreachable sehingga kegagalannya jelas dan cepat. `DROP` akan membuat pengujian menggantung dan menyulitkan pembuktian.

## Soal 19: Hukuman untuk sang pengkhianat

**Soal**
Hitung mundur tinggal beberapa menit. **Armisael tidak boleh lagi bicara dengan siapa pun**, tetapi **Zeruel** di sebelahnya tidak boleh ikut terhukum. Seluruh lalu lintas masuk dan keluar Armisael diblokir, termasuk ke gateway dan tetangga satu switch. Isolasi **tidak boleh dikerjakan di dalam Armisael** karena pengkhianat tidak bisa dipercaya. Untuk uji nc, listener TCP 9000 dinyalakan di Armisael, Zeruel, dan Lilith, sedangkan ke Seele dipakai TCP 53. Buktinya: ping dan nc dari Armisael ke Seele, Zeruel, dan Lilith gagal, sementara dari Zeruel ke Seele dan Lilith berhasil.

**Masalah awal dan yang diminta**
- **Masalah awal**: Armisael masih bebas berkomunikasi dengan seluruh jaringan, termasuk ke gateway dan ke Zeruel yang berada di switch yang sama.
- **Yang diminta**: isolasi dua arah yang tuntas, tetapi terbatas hanya pada satu host, Zeruel tidak boleh kehilangan akses apa pun.
- **Yang harus dilakukan**: rule penolakan di router (Shigeru), ditambah penutupan jalur yang tidak pernah melewati router.
- **Output yang diharapkan**: semua ping dan nc dari Armisael gagal; ping dan nc dari Zeruel tetap berhasil; konfigurasi isolasi berada di router, bukan di host Armisael.

**Konfigurasi**: [`soal19.sh`](Script/Soal_19/Shigeru/soal19.sh) di Shigeru

```bash
iptables -D FORWARD -s 192.228.4.83 -j REJECT 2>/dev/null
iptables -D FORWARD -d 192.228.4.83 -j REJECT 2>/dev/null
iptables -I FORWARD 1 -s 192.228.4.83 -j REJECT   # keluar Armisael
iptables -I FORWARD 2 -d 192.228.4.83 -j REJECT   # masuk Armisael
```

**Kronologi**
1. **Kondisi awal**: Armisael bebas berbicara dengan siapa saja, ke Seele lewat internet, ke Lilith lewat router, dan ke Zeruel langsung di switch yang sama.
2. **Yang harus diperbaiki**: seluruh komunikasi Armisael harus diputus dua arah, sementara Zeruel yang satu switch tidak boleh terkena.
3. **Cara kami memperbaikinya**: aturan utama dipasang di **Shigeru**, bukan di dalam Armisael, sesuai larangan soal. Dua rule `REJECT` disisipkan di puncak chain FORWARD, satu untuk sumber `192.228.4.83` (keluar) dan satu untuk tujuan alamat yang sama (masuk). Penyisipan di posisi teratas penting karena harus berada di atas `ESTABLISHED,RELATED` dan aturan gerbang dari Soal 18; kalau di bawah `ESTABLISHED`, koneksi yang sudah berjalan akan tetap lolos. Kedua rule mencocokkan **satu alamat host**, bukan subnet, sehingga Zeruel tidak mungkin ikut terkena.

![Soal 19, soal19.sh di Shigeru: dua rule REJECT Armisael di puncak FORWARD](Asset/19.1.png)

Terlihat rule `-s 192.228.4.83 -j REJECT` dan `-d 192.228.4.83 -j REJECT` berada di baris pertama dan kedua chain FORWARD, di atas aturan `ESTABLISHED` maupun aturan zona.

4. **Melengkapi jalur yang tidak lewat router.** Trafik ke gateway dan ke Zeruel berjalan di satu segmen switch, sehingga tidak pernah melewati FORWARD Shigeru dan mustahil diputus dari sana. Jalur itu ditutup di node Armisael sendiri:

![Soal 19, armisael19.sh di Armisael: blokir jalur L2 ke gateway dan Zeruel](Asset/19.2.png)

Script menambahkan `REJECT` pada INPUT dan OUTPUT untuk alamat gateway serta Zeruel, dengan `ESTABLISHED,RELATED` dipertahankan agar sesi console yang sedang dipakai tidak terputus. Ini hanya menutup jalur yang secara fisik tidak terlihat router; aturan utama tetap berada di Shigeru.

5. **Hasil akhir: Zeruel tidak ikut terhukum.** Pengujian pertama dijalankan dari Zeruel, tetangga satu switch Armisael:

![Soal 19, verify19 di Zeruel: Seele dan Lilith berhasil, Armisael ditolak](Asset/19.3.png)

Ketiga baris `[PASS]`: ping ke Seele berhasil, ping ke Lilith berhasil, dan ping ke Armisael ditolak. Zeruel tetap bisa keluar dan tetap bisa menjangkau node lain, hanya Armisael yang hilang dari pandangannya.

6. **Hasil akhir: Armisael tidak bisa dihubungi dari luar.** Pengujian berikutnya dari Lilith, yang berada jauh di sisi lain jaringan:

![Soal 19, verify19 di Lilith: ping Armisael ditolak](Asset/19.4.png)

`[PASS] ping Armisael: (ditolak, sesuai aturan)`. Baris `[INFO]` untuk ping Zeruel juga muncul dan itu wajar, dengan gerbang Soal 18 aktif, ping dari luar zona memang ditolak gerbang, bukan karena isolasi Armisael.

7. **Hasil akhir: uji nc dari Armisael.** Selain ping, soal meminta pembuktian lewat TCP. Dari Armisael, tiga tujuan diuji: Seele pada TCP 53, Zeruel dan Lilith pada TCP 9000.

![Soal 19, uji-nc19 di Armisael: nc ke Seele, Zeruel, dan Lilith semuanya gagal](Asset/19.5.png)

Ketiganya `[PASS] ... gagal (sesuai aturan, exit=1)`. Exit code dipakai sebagai bukti karena sebagian node memakai `nc` busybox yang tidak mencetak pesan kesalahan.

8. **Hasil akhir: uji nc dari Zeruel.** Sebagai pembanding, pengujian yang sama dari Zeruel harus berhasil:

![Soal 19, uji-nc19 di Zeruel: nc ke Seele dan Lilith berhasil](Asset/19.6.png)

Kedua tujuan memberi `[PASS] ... koneksi sukses`. Pasangan hasil ini, gagal dari Armisael, berhasil dari Zeruel, adalah inti soal: isolasi tuntas untuk satu host, tanpa menyeret tetangganya.

**Penjelasan**
- **Kenapa aturan utama di router.** Soal melarang isolasi dikerjakan di dalam Armisael karena host yang sudah disusupi tidak bisa dipercaya menjaga aturannya sendiri. Menempatkan rule di Shigeru membuat isolasi berlaku sebelum paket Armisael masuk ke jaringan.
- **Kenapa dua rule, bukan satu.** Isolasi harus dua arah. `-s` menahan paket yang keluar dari Armisael, `-d` menahan paket yang menuju Armisael. Tanpa keduanya, satu arah tetap bisa dipakai berkomunikasi.
- **Kenapa disisipkan di posisi teratas.** Rule iptables dievaluasi berurutan. Kalau `ESTABLISHED,RELATED` atau aturan gerbang berada di atas, paket Armisael bisa diterima lebih dulu. Menyisipkan di posisi 1 dan 2 memastikan isolasi selalu dievaluasi pertama.
- **Kenapa alamat host, bukan subnet.** Rule `-s 192.228.4.83` hanya mengenai Armisael. Zeruel (`.82`) dan Radar di subnet lain tidak tersentuh, inilah yang mencegah hukuman menjalar ke tetangga.
- **Kenapa jalur L2 tetap harus ditutup.** Router hanya melihat paket yang melewatinya. Komunikasi dalam satu switch berjalan langsung antar-host, jadi satu-satunya titik yang bisa memutusnya adalah host itu sendiri.

## Soal 20: Uji kebakaran Geofront (Babak Final)

**Soal**
NERV harus bisa dibangun ulang dengan cepat. Pilih **tiga node** sendiri dengan minimal **satu router**. Di tiap node, simpan dulu rule dengan `iptables-save` ke `/root/<nama>.rules`, lalu hapus semua rule iptables **termasuk tabel nat** dan hapus rute yang ditambahkan sendiri. Pulihkan rule dengan `iptables-restore` dan rute dengan `/root/<nama>.sh`. Pemulihan dilakukan **dua kali berturut-turut**, dan hasilnya harus sama: rule serta rute tidak dobel dan node berfungsi seperti semula. Buktinya jumlah baris `iptables -S` dan `iptables -t nat -S` sama setelah pemulihan pertama dan kedua, serta node berfungsi lagi.

**Masalah awal dan yang diminta**
- **Masalah awal**: seluruh konfigurasi keamanan dan routing berada di memori node. Kalau node mati atau GNS3 di-reload, semuanya hilang dan harus diketik ulang dari awal.
- **Yang diminta**: prosedur pemulihan yang **idempoten**, dijalankan berapa kali pun, hasil akhirnya identik dan tidak menumpuk rule.
- **Yang harus dilakukan**: menguji siklus simpan–hancur–pulih pada tiga node dengan karakter berbeda, lalu membandingkan jumlah baris rule sebelum dan sesudah.
- **Output yang diharapkan**: jumlah baris `iptables -S` dan `iptables -t nat -S` sama pada pemulihan pertama dan kedua, dan layanan tiap node kembali normal.

**Konfigurasi**: [`soal20.sh`](Script/Soal_20/Gendo/soal20.sh) di Gendo

```bash
iptables-save > /root/gendo.rules
ip route save > /root/gendo.routes
iptables -F; iptables -t nat -F; iptables -X
ip route del ...   # rute yang kita tambahkan sendiri
iptables-restore < /root/gendo.rules
bash /root/gendo-rute.sh   # 22 rute statis soal 2 (bukan gendo.sh milik soal 4-5)
```

**Kronologi**
1. **Kondisi awal**: rule firewall dan rute statis hanya hidup di memori. Belum ada prosedur baku untuk memulihkannya, dan belum ada bukti bahwa pemulihan berulang tidak membuat rule menumpuk.
2. **Yang harus diperbaiki**: menyusun urutan simpan–hancur–pulih yang aman dijalankan berulang, dengan bukti berupa angka yang bisa dibandingkan.
3. **Cara kami memperbaikinya**: tiga node dipilih karena karakter state-nya berbeda, **Gendo** (router dengan 22 rute statis, NAT, dan firewall), **Magi-Casper** (hardening Soal 11–12), dan **Tokyo3-Core** (rate-limit Soal 15 dan pencatatan Soal 16). Di tiap node, script menyimpan `iptables-save` lebih dulu, menghitung jumlah baris sebagai patokan, lalu menghancurkan semua tabel (`filter`, `nat`, `mangle`, `raw`) dan mengembalikan policy ke `ACCEPT`. Rute statis dihapus selektif: hanya entri yang bukan `proto kernel`, bukan `scope link`, dan bukan `default`, sehingga rute connected dan default dari DHCP tetap aman. Pemulihan dilakukan dengan `iptables-restore` dari file snapshot, lalu rute dikembalikan lewat script. Khusus Gendo, rute dipulihkan melalui `/root/gendo-rute.sh` yang dibuat ulang setiap kali script berjalan; nama itu dipilih karena `/root/gendo.sh` sudah dipakai untuk NAT dan firewall dari Soal 4–5. Script juga menolak membuat snapshot kosong, sehingga backup yang baik tidak pernah tertimpa ketika script dijalankan ulang setelah kegagalan.

![Soal 20, soal20.sh di Gendo: siklus hancur dan pulih, kondisi awal filter=10 nat=5](Asset/20.1.png)

Patokan awalnya `filter=10 nat=5`. Setelah penghancuran turun menjadi `filter=3 nat=4`, tersisa hanya policy dan rule bawaan. Angka inilah yang kemudian harus kembali sama pada setiap pemulihan.

4. **Hasil akhir: Magi-Casper.** Node kedua diuji dengan pola yang sama, dan hasilnya bisa dibandingkan langsung:

![Soal 20, soal20.sh di Magi-Casper: 2 siklus, policy DROP pulih](Asset/20.2.png)

Kondisi awal `filter=7`, setelah hancur `filter=3`, dan setelah pulih kembali `filter=7`. Pemeriksaan fungsi juga lolos: policy INPUT kembali `DROP` dan rule hardening terpasang lagi.

5. **Hasil akhir: Tokyo3-Core.** Node ketiga menyimpan rule paling banyak karena menampung hasil dua soal sekaligus:

![Soal 20, soal20.sh di Tokyo3-Core: 2 siklus pemulihan](Asset/20.3.png)

Kondisi awal `filter=12`, turun ke `filter=3` saat dihancurkan, lalu dipulihkan kembali ke angka semula. Karena snapshot diambil sekali di awal dan dipakai untuk kedua siklus, jumlah baris pada pemulihan pertama dan kedua selalu identik, tidak ada rule yang menumpuk.

6. **Hasil akhir: Tokyo3-Core berfungsi lagi.** Setelah pemulihan, layanan diuji dari node lain agar tidak sekadar melihat rule, tetapi memastikan trafiknya benar-benar dilayani:

![Soal 20, verify20-tokyo3 di Lilith: port 80/8080 dan ping berfungsi lagi](Asset/20.4.png)

Port 80 menjawab `Welcome to Tokyo3-Core`, port 8080 menjawab `syifa imutz`, dan ping biasa berhasil. Ketiganya `[PASS]`, menandakan node kembali ke kondisi sebelum uji kebakaran.

7. **Hasil akhir: Magi-Casper berfungsi lagi.** Node ini punya dua perilaku yang harus bertahan sekaligus: ping masuk ditolak, tetapi TCP 5000 tetap dilayani.

![Soal 20, verify20-casper di Unit-00: anti-ping tetap, nc 5000 berhasil](Asset/20.5.png)

`[PASS] ping ke Casper tetap ditolak (hardening pulih)` dan `[PASS] nc TCP 5000 berhasil (izin pulih)`. Ini membuktikan pemulihan mengembalikan aturan yang rumit, bukan hanya policy.

8. **Hasil akhir: pemeriksaan ringkas tiap node.** Sebagai penutup, satu script pemeriksa dijalankan di ketiga node untuk menampilkan angka baris, keberadaan file backup, dan status fungsi dalam satu layar:

![Soal 20, cek20.sh di Gendo: baris rule, backup, dan fungsi](Asset/20.6.png)

Gendo mencatat `iptables -S = 10 baris` dan `iptables -t nat -S = 5 baris`, sama dengan patokan awal sebelum uji, serta file `/root/gendo.rules` yang tersimpan. Angka yang kembali ke nilai awal inilah bukti pemulihan berjalan penuh.

![Soal 20, cek20.sh di Tokyo3-Core: baris rule, backup, dan fungsi](Asset/20.7.png)

Tokyo3-Core mencatat `12 baris` pada filter dan `4 baris` pada nat, dengan backup `/root/tokyo3-core.rules` berisi 16 baris. Jumlahnya konsisten dengan rule Soal 15 dan 16 yang dipulihkan.

![Soal 20, cek20.sh di Magi-Casper: baris rule, backup, dan fungsi](Asset/20.8.png)

Magi-Casper mencatat `7 baris` pada filter dan `4 baris` pada nat. Ketiga node melaporkan status yang sama: rule kembali utuh, backup tersedia, dan fungsi berjalan.

**Penjelasan**
- **Kenapa jumlah baris dipakai sebagai bukti.** Idempoten berarti menjalankan prosedur dua kali menghasilkan keadaan yang sama. Kalau `iptables-restore` dijalankan tanpa menghapus rule lama, baris akan bertambah setiap siklus. Angka yang tetap sama membuktikan siklus benar-benar bersih.
- **Kenapa rute dihapus selektif.** Menghapus seluruh tabel routing akan memutus rute connected dan default dari DHCP, sehingga node kehilangan jalur bahkan sebelum sempat dipulihkan. Filter `proto kernel`, `scope link`, dan `default` menyisakan jalur yang memang bukan milik kita.
- **Kenapa minimal satu router.** Router menyimpan state paling kompleks: rute statis, NAT, dan firewall sekaligus. Kalau router berhasil dipulihkan, node tipe lain dengan state lebih sederhana pasti bisa.
- **Kenapa rute dipulihkan lewat script, bukan dump.** `ip route save` tidak selalu mengembalikan rute dengan rapi di dalam container GNS3. Script `/root/gendo-rute.sh` yang berisi `ip route replace` bersifat idempoten, dijalankan berkali-kali pun hasilnya sama, tanpa entri ganda.
- **Kenapa snapshot dijaga dari kondisi kosong.** Kalau script dijalankan ulang setelah kegagalan, node bisa dalam keadaan tanpa rule. Tanpa pengaman, snapshot kosong akan menimpa backup yang masih baik dan kerusakan menjadi permanen.

