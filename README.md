# Laporan Praktikum Modul 5: Operation Geofront

**Komunikasi Data & Jaringan Komputer 2026 · Kelompok K-34**

| Nama                          | NRP          |
| ----------------------------- | ------------ |
| Muhammad Syadzili Abdul Muhyi | 5027251030   |
| Bambang Nasarillah Kurniawan  | 590272251110 |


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

**Konfigurasi**: file lengkap [`VLSM-Modul-5.xlsx`](../VLSM-Modul-5.xlsx), pohon teks [`pohon-ip.txt`](../Script/Soal_1/pohon-ip.txt)

| No | Subnet | Host | Prefix | Network | Gateway | Broadcast | Usable | Sisa |
|---|---|---|---|---|---|---|---|---|
| 1 | Quarters | 500 | /23 | 192.228.0.0 | 192.228.0.1 | 192.228.1.255 | 510 | 9 |
| 2 | Comm-Net | 200 | /24 | 192.228.2.0 | 192.228.2.1 | 192.228.2.255 | 254 | 53 |
| 3 | Hangar-Crew | 100 | /25 | 192.228.3.0 | 192.228.3.1 | 192.228.3.127 | 126 | 25 |
| 4 | Sachiel (Bunker) | 55 | /26 | 192.228.3.128 | 192.228.3.129 | 192.228.3.191 | 62 | 6 |
| 5 | Medic (Pen-Pen + Medic-Bay) | 26 | /27 | 192.228.3.192 | 192.228.3.193 | 192.228.3.223 | 30 | 3 |
| 6 | Relay-Node | 25 | /27 | 192.228.3.224 | 192.228.3.225 | 192.228.3.255 | 30 | 4 |
| 7 | Garden-Staff | 14 | /27 | 192.228.4.0 | 192.228.4.1 | 192.228.4.31 | 30 | 15 |
| 8 | Dock-Crew | 12 | /28 | 192.228.4.32 | 192.228.4.33 | 192.228.4.47 | 14 | 1 |
| 9 | **Lab (Entry + Dummy)** | 5 | /29 | 192.228.4.48 | 192.228.4.49 | 192.228.4.55 | 6 | 0 |
| 10 | Terminal (3 MAGI) | 3 | /29 | 192.228.4.56 | 192.228.4.57 | 192.228.4.63 | 6 | 2 |
| 11 | Cage (3 Unit) | 3 | /29 | 192.228.4.64 | 192.228.4.65 | 192.228.4.71 | 6 | 2 |
| 12 | Dogma (Lilith + Adam) | 2 | /29 | 192.228.4.72 | 192.228.4.73 | 192.228.4.79 | 6 | 3 |
| 13 | **Monolith (Zeruel + Armisael)** | 2 | /29 | 192.228.4.80 | 192.228.4.81 | 192.228.4.87 | 6 | 3 |
| 14 | Radar-Array | 4 | /29 | 192.228.4.88 | 192.228.4.89 | 192.228.4.95 | 6 | 1 |
| 15 | Archive-Vault | 1 | /30 | 192.228.4.96 | 192.228.4.97 | 192.228.4.99 | 2 | 0 |
| 16 | Intel (Spy) | 1 | /30 | 192.228.4.100 | 192.228.4.101 | 192.228.4.103 | 2 | 0 |
| 17 | Cmd (Tokyo3-Core) | 1 | /30 | 192.228.4.104 | 192.228.4.105 | 192.228.4.107 | 2 | 0 |
| 18 sampai 33 | 16 link antar-router |  | /30 | 192.228.4.108 sampai .171 |  |  | 2 | 0 |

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

**Konfigurasi**: [`soal23.sh`](../Script/Soal_2_3/Gendo/soal23.sh) (dijalankan sekali di Gendo, push ke 17 router lewat console GNS3), fallback [`router.sh`](../Script/Soal_2_3/Semua-Router/router.sh), persist [`autostart23.sh`](../Script/Soal_2_3/Gendo/autostart23.sh)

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

**Konfigurasi**: rute di [`soal23.sh`](../Script/Soal_2_3/Gendo/soal23.sh); IP sementara node uji di `Script/Soal_2_3/{Armisael,Lilith,Sachiel,Comm-Net}/*-tmp.sh`

| Rute ringkas di Gendo | Menggabungkan |
|---|---|
| `192.228.4.112/29 via Yui` | link Yui-Shinji `.112/30` + Yui-Rei `.116/30` |
| `192.228.4.136/29 via Asuka` | link Asuka-Kensuke `.136/30` + Asuka-Ritsuko `.140/30` |
| `192.228.4.80/28 via Shigeru` | Monolith `.80/29` + Radar `.88/29` |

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

**Konfigurasi**: [`gendo.sh`](../Script/Soal_4_5/Gendo/gendo.sh)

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

**Konfigurasi**: [`gendo.sh`](../Script/Soal_4_5/Gendo/gendo.sh)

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

**Konfigurasi**: [`soal6.sh`](../Script/Soal_6/Gendo/soal6.sh) (dari Gendo, push ke 25 node), fallback [`node.sh`](../Script/Soal_6/Semua-Node/node.sh)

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

**Konfigurasi**: [`Casper`](../Script/Soal_7/Magi-Casper/soal7.sh) · [`Balthasar`](../Script/Soal_7/Magi-Balthasar/soal7.sh) · [`Melchior`](../Script/Soal_7/Magi-Melchior/soal7.sh)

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

**Konfigurasi**: [`Pen-Pen`](../Script/Soal_8/Pen-Pen/soal8.sh) · [`Tokyo3-Core`](../Script/Soal_8/Tokyo3-Core/soal8.sh)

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

**Konfigurasi**: [`soal9.sh`](../Script/Soal_9/Shigeru/soal9.sh) di Shigeru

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

**Konfigurasi**: [`Misato/soal10.sh`](../Script/Soal_10/Misato/soal10.sh) · [`Gendo/soal10.sh`](../Script/Soal_10/Gendo/soal10.sh)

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

**Konfigurasi**: [`soal11.sh`](../Script/Soal_11/Magi-Casper/soal11.sh) di Magi-Casper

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

**Konfigurasi**: [`soal12.sh`](../Script/Soal_12/Magi-Casper/soal12.sh) di Magi-Casper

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
