# Jarkom-Modul-2-2026-K-30

| Nama | NRP |
| --- | --- |
| Yuan Banny Albyan | 5027241027 |
| Akbar Reyhan Fabian Susanto | 5027251053 |

---

## 1. Konfigurasi Default Gateaway

Topologi menggunakan `rootkit` sebagai router utama yang terhubung ke NAT dan lima jaringan internal. Setiap interface pada `rootkit` digunakan untuk satu jaringan/subnet.

### Konfigurasi Interface Rootkit

| Interface | Terhubung ke | IP Rootkit | Subnet |
|---|---|---|---|
| `eth0` | NAT | DHCP | Internet |
| `eth1` | Switch1 | `192.226.1.1/24` | `192.226.1.0/24` |
| `eth2` | Switch4 | `192.226.2.1/24` | `192.226.2.0/24` |
| `eth3` | Switch5 | `192.226.3.1/24` | `192.226.3.0/24` |
| `eth4` | Switch6 | `192.226.4.1/24` | `192.226.4.0/24` |
| `eth5` | Switch7 | `192.226.5.1/24` | `192.226.5.0/24` |

**Topology**

![](./assets/1-1-topology.png)

**Test Ping**

![](./assets/1-2-test-ping-rootkit.png)

---

## 2. Konfigurasi IP Client

Mengonfigurasi IP setiap client (Disini menggunakan debinet) agar dapat mengakses internet keluar.

### Konfigurasi Leaf/Client

#### Switch1

Switch1 terhubung ke `eth1` pada rootkit. Jaringan ini memiliki dua switch turunan, yaitu Switch2 dan Switch3.

| Node | IP Address | Gateway |
|---|---|---|
| prab | `192.226.1.2/24` | `192.226.1.1` |
| tedd | `192.226.1.3/24` | `192.226.1.1` |
| obladi | `192.226.1.4/24` | `192.226.1.1` |
| desmond | `192.226.1.5/24` | `192.226.1.1` |
| oblada | `192.226.1.6/24` | `192.226.1.1` |
| molly | `192.226.1.7/24` | `192.226.1.1` |

#### Switch4

Switch4 terhubung ke `eth2` pada rootkit.

| Node | IP Address | Gateway |
|---|---|---|
| abbey | `192.226.2.2/24` | `192.226.2.1` |

#### Switch5

Switch5 terhubung ke `eth3` pada rootkit.

| Node | IP Address | Gateway |
|---|---|---|
| penny | `192.226.3.2/24` | `192.226.3.1` |

#### Switch6

Switch6 terhubung ke `eth4` pada rootkit. Alamat IP client diberikan secara berurutan berdasarkan nama node.

| Node | IP Address | Gateway |
|---|---|---|
| alpha | `192.226.4.2/24` | `192.226.4.1` |
| beta | `192.226.4.3/24` | `192.226.4.1` |
| gamma | `192.226.4.4/24` | `192.226.4.1` |

#### Switch7

Switch7 terhubung ke `eth5` pada rootkit. Alamat IP client diberikan secara berurutan berdasarkan nama node.

| Node | IP Address | Gateway |
|---|---|---|
| delta | `192.226.5.2/24` | `192.226.5.1` |
| epsilon | `192.226.5.3/24` | `192.226.5.1` |

### Routing dan NAT

`rootkit` berfungsi sebagai router yang menghubungkan seluruh jaringan internal dengan Internet melalui interface `eth0`.

IP forwarding diaktifkan pada rootkit dan NAT menggunakan `MASQUERADE` pada interface `eth0`. Dengan konfigurasi tersebut, seluruh client pada jaringan `192.226.1.0/24` hingga `192.226.5.0/24` dapat mengakses jaringan luar melalui rootkit.

**Test ping ke google.com**

![](./assets/2-1-test-ping-google-1.png)
![](./assets/2-2-test-ping-google-2.png)

---

## 3. Cek Sinkronisasi Antardivisi dan Tambahkan Resolver 192.168.122.1

Membuat file `init.sh` pada direktori `/root/` di setiap client agar setiap kali GNS3 dibuka, `nameserver 192.168.122.1` akan tetap ada pada `/etc/resolv.conf`

```bash
#!/bin/sh

echo "nameserver 192.168.122.1" > /etc/resolv.conf
```

**Test ping antarnodes**

![](./assets/3-1-test-ping-nodes-1.png)
![](./assets/3-2-test-ping-nodes-2.png)

---

## 4. Setup DNS Server Master, Secondary, dan Forwarding

Melakukan konfigurasi ke node `prab` dan `tedd` untuk membuat DNS Server dengan apex `K30.com`. Membuat script berikut untuk dijalankan pada kedua node tersebut.

`setup_dns_prab.sh`

```bash
#!/bin/bash

DOMAIN="K30.com"
PRAB_IP="192.226.1.2"
TEDD_IP="192.226.1.3"
PENNY_IP="192.226.3.2"
FORWARDER="192.168.122.1"

echo "=== Install BIND9 ==="
apt update
apt install bind9 bind9utils dnsutils -y
ln -s /etc/init.d/named /etc/init.d/bind9

echo "=== Create zone directory ==="
mkdir -p /etc/bind/K30

echo "=== Configure named.conf.options ==="
cat > /etc/bind/named.conf.options <<EOF
options {
    directory "/var/cache/bind";

    recursion yes;

    allow-query { any; };

    forwarders {
        ${FORWARDER};
    };

    dnssec-validation auto;

    listen-on { any; };
    listen-on-v6 { any; };
};
EOF

echo "=== Configure authoritative zone ==="
cat > /etc/bind/named.conf.local <<EOF
zone "${DOMAIN}" {
    type master;
    file "/etc/bind/K30/K30.com";

    notify yes;
    also-notify { ${TEDD_IP}; };

    allow-transfer { ${TEDD_IP}; };
};
EOF

echo "=== Create zone file ==="
cat > /etc/bind/K30/K30.com <<EOF
\$TTL 86400

@       IN      SOA     prab.${DOMAIN}. root.${DOMAIN}. (
                        2026092801
                        3600
                        1800
                        604800
                        86400
)

@       IN      NS      prab.${DOMAIN}.
@       IN      NS      tedd.${DOMAIN}.

prab    IN      A       ${PRAB_IP}
tedd    IN      A       ${TEDD_IP}

@       IN      A       ${PENNY_IP}
EOF

echo "=== Check BIND configuration ==="
named-checkconf

if [ $? -ne 0 ]; then
    echo "ERROR: named-checkconf FAILED!"
    exit 1
fi

echo "=== Check zone ==="
named-checkzone ${DOMAIN} /etc/bind/K30/K30.com

if [ $? -ne 0 ]; then
    echo "ERROR: named-checkzone FAILED!"
    exit 1
fi

echo "=== Restarting BIND9 ==="
service bind9 restart

echo "=== Configure resolver ==="
cat > /etc/resolv.conf <<EOF
nameserver ${PRAB_IP}
nameserver ${TEDD_IP}
nameserver ${FORWARDER}
EOF

echo
echo "========================================"
echo "   PRAB - MASTER DNS CONFIGURED"
echo "========================================"
echo
echo "Zone      : ${DOMAIN}"
echo "Master    : prab.${DOMAIN} (${PRAB_IP})"
echo "Secondary : tedd.${DOMAIN} (${TEDD_IP})"
echo "Apex      : ${PENNY_IP}"
echo "Forwarder : ${FORWARDER}"
echo
echo "Zone file:"
echo "/etc/bind/K30/K30.com"
echo
echo "Resolver:"
cat /etc/resolv.conf
echo
echo "Test:"
echo "dig @${PRAB_IP} ${DOMAIN} SOA"
echo "dig @${PRAB_IP} ${DOMAIN} NS"
echo "dig @${PRAB_IP} prab.${DOMAIN} A"
echo "dig @${PRAB_IP} tedd.${DOMAIN} A"
echo "dig @${PRAB_IP} ${DOMAIN} A"
```

`setup_dns_tedd.sh`

```bash
#!/bin/bash

DOMAIN="K30.com"
PRAB_IP="192.226.1.2"
TEDD_IP="192.226.1.3"
FORWARDER="192.168.122.1"

echo "=== Install BIND9 ==="
apt update
apt install bind9 bind9utils dnsutils -y
ln -s /etc/init.d/named /etc/init.d/bind9

echo "=== Configure named.conf.options ==="
cat > /etc/bind/named.conf.options <<EOF
options {
    directory "/var/cache/bind";

    recursion yes;

    allow-query { any; };

    forwarders {
        ${FORWARDER};
    };

    dnssec-validation auto;

    listen-on { any; };
    listen-on-v6 { any; };
};
EOF

echo "=== Configure secondary zone ==="
cat > /etc/bind/named.conf.local <<EOF
zone "${DOMAIN}" {
    type secondary;
    primaries { ${PRAB_IP}; };
    file "/var/cache/bind/K30.com";
};
EOF

echo "=== Check BIND configuration ==="
named-checkconf

if [ $? -ne 0 ]; then
    echo "ERROR: named-checkconf FAILED!"
    exit 1
fi

echo "=== Restarting BIND9 ==="
service bind9 restart

echo "=== Configure resolver ==="
cat > /etc/resolv.conf <<EOF
nameserver ${PRAB_IP}
nameserver ${TEDD_IP}
nameserver ${FORWARDER}
EOF

echo
echo "========================================"
echo "   TEDD - SECONDARY DNS CONFIGURED"
echo "========================================"
echo
echo "Zone      : ${DOMAIN}"
echo "Primary   : prab.${DOMAIN} (${PRAB_IP})"
echo "Secondary : tedd.${DOMAIN} (${TEDD_IP})"
echo
echo "Waiting for zone transfer..."
sleep 3

echo
echo "=== Test zone transfer ==="
dig @${TEDD_IP} ${DOMAIN} SOA

echo
echo "=== Resolver ==="
cat /etc/resolv.conf
```

Lalu memperbarui `init.sh` pada setiap node agar memasukkan IP milik `prab` dan `tedd` ke dalam `resolv.conf` mereka:

```bash
#!/bin/sh

cat > /etc/resolv.conf <<EOF
nameserver 192.226.1.2
nameserver 192.226.1.3
nameserver 192.168.122.1
EOF
```

Melakukan testing query ke domain apex dan memastikan dijawab benar oleh node `prab` dan `tedd`

![](./assets/4-1-verifikasi-query.png)

---

### 5. Verifikasi Hostname dan Pembuatan Domain untuk Masing-Masing Node

Memperbarui `init.sh` pada setiap node untuk membuat hostname mereka di awal dan memasukkannya ke `etc/hostname`.

```bash
#!/bin/sh

hostname <nama-node>
echo "<nama-node>" > /etc/hostname

cat > /etc/resolv.conf <<EOF
nameserver 192.226.1.2
nameserver 192.226.1.3
nameserver 192.168.122.1
EOF
```

Lalu membuat file `set_nodes_domain.sh` yang memperbarui zone file agar langsung memasukkan domain masing-masing node beserta IP nya ke dalam `/etc/bind/K30/K30.com`:

```bash
echo "=== Updating zone file ==="
cat > /etc/bind/K30/K30.com <<EOF
\$TTL 86400

@       IN      SOA     prab.${DOMAIN}. root.${DOMAIN}. (
                        2026092902
                        3600
                        1800
                        604800
                        86400
)

@       IN      NS      prab.${DOMAIN}.
@       IN      NS      tedd.${DOMAIN}.

prab    IN      A       ${PRAB_IP}
tedd    IN      A       ${TEDD_IP}

@       IN      A       ${PENNY_IP}

alpha   IN      A       192.226.4.2
beta    IN      A       192.226.4.3
gamma   IN      A       192.226.4.4

delta   IN      A       192.226.5.2
epsilon IN      A       192.226.5.3

abbey   IN      A       192.226.2.2
penny   IN      A       192.226.3.2

obladi  IN      A       192.226.1.4
desmond IN      A       192.226.1.5
oblada  IN      A       192.226.1.6
molly   IN      A       192.226.1.7
EOF
```

Lalu melakukan restart pada bind9 menggunakan

```bash
service bind9 restart
```

**Testing Hasil Konfigurasi dengan `dig`**

![](./assets/5-1-testing-domain.png)

---

## 6. Memastikan Kesamaan Serial SOA Milik `prab` dan `tedd`

Untuk memastikan kesamaannya, dilakukan command `dig` untuk mengambil informasi domain apex `K30.com` dengan bertanya ke masing-masing `prab` dan `tedd`

Hasil `dig` melalui `prab`:

![](./assets/6-1-serial-soa-prab.png)

Hasil `dig` melalui `tedd`:

![](./assets/6-2-serial-soa-tedd.png)

Dapat dilihat bahwa keduanya memiliki serial SOA `2026092902`

Meski begitu, file zone yang disalin oleh `tedd` dari `prab` terlihat rusak ketika diintip menggunakan `cat`. Hal ini diasumsikan karena `tedd` menyalin file zone tersebut dalam bentuk binary.

Perbandingan kedua file zone:

`prab`:

![](./assets/6-3-zone-file-prab.png)

`tedd`:

![](./assets/6-4-zone-file-tedd.png)

---

## 7. Konfigurasi Web Statis, Web Dinamis, dan CNAME

Menambahkan baris konfigurasi pada file `/etc/bind/K30/K30.com` di `prab` untuk menetapkan IP `obladi` dan `desmond` sebagai static web `vault.K30.com`, `oblada` dan IP `molly` sebagai dynamic web `core.K30.com`, dan CNAME Record `www.K30.com` ke `penny.K30.com` dan `static.K30.com` ke `abbey.K30.com`.

```bash
vault   IN      A       192.226.1.4
vault   IN      A       192.226.1.5

core    IN      A       192.226.1.6
core    IN      A       192.226.1.7

www     IN      CNAME   penny.K30.com.
static  IN      CNAME   abbey.K30.com.
```

Lalu melakukan verifikasi dari `beta` dan `epsilon` untuk memastikan bahwa seluruh hostname tersebut terpetakan dengan benar ke resolvernya.

File verifikasi `verifikasi_hostname.sh`

```bash
#!/bin/bash

echo "===Checking Obladi and Desmond Static Web==="
dig @192.226.1.2 vault.K30.com

echo "===Checking Oblada and Molly as Dynamic Web==="
dig @192.226.1.2 core.K30.com

echo "===Checking CNAME Resolver Configuration==="
dig @192.226.1.2 www.K30.com
dig @192.226.1.2 static.K30.com
```

Hasil verifikasi:

![](./assets/7-1-verifikasi-hostname-1.png)
![](./assets/7-2-verifikasi-hostname-2.png)

---

## 8. Konfigurasi Reverse DNS dan PTR Record

Menambahkan konfigurasi **Reverse DNS** pada file `/etc/bind/named.conf.local` di `prab` untuk membuat reverse zone pada masing-masing segmen jaringan. Reverse DNS digunakan untuk melakukan pencarian balik dari **IP address menjadi hostname** menggunakan `PTR Record`.

Pada `prab` sebagai **DNS Master**, ditambahkan baris konfigurasi sebagai berikut:

```conf
zone "1.226.192.in-addr.arpa" {
    type master;
    file "/etc/bind/K30/1.226.192.in-addr.arpa";
    notify yes;
    also-notify { 192.226.1.3; };
    allow-transfer { 192.226.1.3; };
};

zone "2.226.192.in-addr.arpa" {
    type master;
    file "/etc/bind/K30/2.226.192.in-addr.arpa";
    notify yes;
    also-notify { 192.226.1.3; };
    allow-transfer { 192.226.1.3; };
};

zone "3.226.192.in-addr.arpa" {
    type master;
    file "/etc/bind/K30/3.226.192.in-addr.arpa";
    notify yes;
    also-notify { 192.226.1.3; };
    allow-transfer { 192.226.1.3; };
};
```

Kemudian membuat file reverse zone pada direktori `/etc/bind/K30/`.

### Reverse Zone `1.226.192.in-addr.arpa`

Digunakan untuk memetakan IP `192.226.1.4` dan `192.226.1.5` sebagai `vault.K30.com`, serta IP `192.226.1.6` dan `192.226.1.7` sebagai `core.K30.com`.

```dns
$TTL 86400

@   IN  SOA     prab.K30.com. root.K30.com. (
                2026092901
                3600
                1800
                604800
                86400
)

    IN  NS      prab.K30.com.
    IN  NS      tedd.K30.com.

4   IN  PTR     vault.K30.com.
5   IN  PTR     vault.K30.com.

6   IN  PTR     core.K30.com.
7   IN  PTR     core.K30.com.
```

### Reverse Zone `2.226.192.in-addr.arpa`

Digunakan untuk memetakan IP `192.226.2.2` sebagai `abbey.K30.com`.

```dns
$TTL 86400

@   IN  SOA     prab.K30.com. root.K30.com. (
                2026092901
                3600
                1800
                604800
                86400
)

    IN  NS      prab.K30.com.
    IN  NS      tedd.K30.com.

2   IN  PTR     abbey.K30.com.
```

### Reverse Zone `3.226.192.in-addr.arpa`

Digunakan untuk memetakan IP `192.226.3.2` sebagai `penny.K30.com`.

```dns
$TTL 86400

@   IN  SOA     prab.K30.com. root.K30.com. (
                2026092901
                3600
                1800
                604800
                86400
)

    IN  NS      prab.K30.com.
    IN  NS      tedd.K30.com.

2   IN  PTR     penny.K30.com.
```

Selanjutnya, pada `tedd` sebagai **DNS Secondary**, ditambahkan konfigurasi reverse zone pada file `/etc/bind/named.conf.local` untuk menerima salinan zone dari `prab`.

```conf
zone "1.226.192.in-addr.arpa" {
    type secondary;
    primaries { 192.226.1.2; };
    file "/var/cache/bind/1.226.192.in-addr.arpa";
};

zone "2.226.192.in-addr.arpa" {
    type secondary;
    primaries { 192.226.1.2; };
    file "/var/cache/bind/2.226.192.in-addr.arpa";
};

zone "3.226.192.in-addr.arpa" {
    type secondary;
    primaries { 192.226.1.2; };
    file "/var/cache/bind/3.226.192.in-addr.arpa";
};
```

Konfigurasi tersebut membuat `tedd` memperoleh salinan ketiga reverse zone dari `prab` melalui mekanisme **zone transfer**.

Kemudian dilakukan verifikasi menggunakan perintah `dig` untuk memastikan setiap IP address dapat dikembalikan menjadi hostname yang sesuai.

File verifikasi `verifikasi_reverse_dns.sh`:

```bash
#!/bin/bash

echo "=== Checking Abbey Reverse DNS ==="
dig @192.226.1.2 -x 192.226.2.2

echo "=== Checking Penny Reverse DNS ==="
dig @192.226.1.2 -x 192.226.3.2

echo "=== Checking Vault Reverse DNS ==="
dig @192.226.1.2 -x 192.226.1.4
dig @192.226.1.2 -x 192.226.1.5

echo "=== Checking Core Reverse DNS ==="
dig @192.226.1.2 -x 192.226.1.6
dig @192.226.1.2 -x 192.226.1.7
```

Hasil verifikasi menunjukkan bahwa setiap IP address berhasil dipetakan kembali ke hostname yang sesuai:

```text
192.226.2.2 → abbey.K30.com.
192.226.3.2 → penny.K30.com.
192.226.1.4 → vault.K30.com.
192.226.1.5 → vault.K30.com.
192.226.1.6 → core.K30.com.
192.226.1.7 → core.K30.com.
```

Verifikasi juga dilakukan melalui `tedd` untuk memastikan reverse zone hasil **zone transfer** dapat digunakan oleh DNS Secondary.

```bash
dig @192.226.1.3 -x 192.226.2.2
dig @192.226.1.3 -x 192.226.3.2
dig @192.226.1.3 -x 192.226.1.4
dig @192.226.1.3 -x 192.226.1.6
```

Hasil Verifikasi:

![](./assets/8-1-verifikasi-reverse-1.png)
![](./assets/8-2-verifikasi-reverse-2.png)
![](./assets/8-3-verifikasi-reverse-3.png)

Hasil tersebut menunjukkan bahwa `prab` sebagai DNS Master dan `tedd` sebagai DNS Secondary dapat memberikan jawaban reverse DNS untuk hostname yang telah dikonfigurasi.

---

## 9. Konfigurasi Web Statis dengan Apache dan Directory Listing

Menjalankan layanan web statis pada node area **vault**, yaitu `obladi`, menggunakan Apache. Web server dikonfigurasi untuk menggunakan folder `/arsip/` sebagai `DocumentRoot` dan mengaktifkan fitur **autoindex (directory listing)** sehingga seluruh file dan direktori di dalam `/arsip/` dapat ditampilkan dan ditelusuri melalui browser berbasis teks.

Pertama dilakukan instalasi Apache pada node `obladi`.

```bash
apt update
apt install apache2 -y
```

Kemudian membuat direktori `/arsip/` beserta beberapa file sebagai data yang akan ditampilkan oleh Apache.

```bash
mkdir -p /arsip

touch /arsip/dokumen1.txt
touch /arsip/dokumen2.txt
touch /arsip/laporan.pdf

mkdir -p /arsip/data
```

Selanjutnya mengaktifkan fitur `autoindex` pada Apache.

```bash
a2enmod autoindex
```

Kemudian dibuat konfigurasi Virtual Host untuk hostname `vault.K30.com` pada file `/etc/apache2/sites-available/vault.conf`.

```apache
<VirtualHost *:80>
    ServerName vault.K30.com

    DocumentRoot /arsip

    <Directory /arsip>
        Options Indexes
        AllowOverride None
        Require all granted
    </Directory>
</VirtualHost>
```

Konfigurasi tersebut membuat Apache melayani request untuk hostname `vault.K30.com` dan menjadikan `/arsip/` sebagai direktori utama. Opsi `Indexes` digunakan untuk mengaktifkan fitur directory listing sehingga isi direktori dapat ditampilkan apabila tidak terdapat file `index.html`.

Selanjutnya konfigurasi Virtual Host diaktifkan dan konfigurasi default Apache dinonaktifkan.

```bash
a2ensite vault.conf
a2dissite 000-default.conf
```

Kemudian Apache dijalankan kembali menggunakan:

```bash
service apache2 restart
```

Verifikasi hostname dilakukan menggunakan DNS Master `prab` dengan perintah:

```bash
dig @192.226.1.2 vault.K30.com
```

![](./assets/9-1-cek-resolve.png)

Setelah hostname berhasil di-resolve, dilakukan pengujian web menggunakan `lynx` sesuai dengan mekanisme pengujian pada praktikum.

```bash
lynx http://vault.K30.com
```

![](./assets/9-2-browser-vault.png)

Untuk menampilkan hasil directory listing langsung pada terminal dapat digunakan:

```bash
lynx -dump http://vault.K30.com
```

![](./assets/9-3-dump-vault.png)

Hasil pengujian menunjukkan bahwa `vault.K30.com` berhasil mengakses layanan web Apache dan menampilkan isi direktori `/arsip/`. Pengujian dilakukan melalui **hostname** dan bukan melalui IP address.

---

## 10. Konfigurasi Web Dinamis dengan Nginx dan PHP-FPM

Menjalankan layanan web dinamis pada node area **core**, yaitu `oblada`, menggunakan **Nginx** sebagai web server dan **PHP-FPM** sebagai pemroses PHP. Web server dikonfigurasi agar hostname `core.K30.com` dapat digunakan untuk mengakses halaman beranda dan halaman profil.

Selain itu, diterapkan aturan routing pada Nginx sehingga halaman profil dapat diakses menggunakan URL `/profil` tanpa menuliskan ekstensi `.php`.

Pertama dilakukan instalasi Nginx dan PHP-FPM pada node `oblada`.

```bash
apt update
apt install nginx php8.4-fpm php8.4-cli -y
```

Kemudian menjalankan layanan PHP-FPM menggunakan `service`.

```bash
service php8.4-fpm start
```

Direktori web dibuat pada `/var/www/core`.

```bash
mkdir -p /var/www/core
```

Kemudian dibuat halaman utama `index.php`.

```php
<!DOCTYPE html>
<html>
<head>
    <title>Core K30</title>
</head>
<body>

<h1>Selamat Datang di Core.K30.com</h1>

<p>Ini adalah halaman beranda web dinamis.</p>

<a href="/profil">Lihat Profil</a>

</body>
</html>
```

Selanjutnya dibuat halaman profil pada file `profil.php`.

```php
<!DOCTYPE html>
<html>
<head>
    <title>Profil - Core K30</title>
</head>
<body>

<h1>Halaman Profil</h1>

<p>Ini adalah halaman profil Core.K30.com.</p>

<a href="/">Kembali ke Beranda</a>

</body>
</html>
```

Kemudian dibuat konfigurasi Nginx pada file `/etc/nginx/sites-available/core`.

```nginx
server {
    listen 80;
    server_name core.K30.com;

    root /var/www/core;
    index index.php index.html;

    location / {
        try_files $uri $uri/ /index.php?$query_string;
    }

    location /profil {
        try_files $uri /profil.php?$query_string;
    }

    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/run/php/php8.4-fpm.sock;
    }
}
```

Konfigurasi tersebut membuat Nginx melayani hostname `core.K30.com` dan menggunakan `/var/www/core` sebagai direktori web. Request menuju file PHP diteruskan kepada PHP-FPM melalui socket `/run/php/php8.4-fpm.sock`.

Aturan pada `location /profil` digunakan agar URL:

```text
http://core.K30.com/profil
```

dapat mengakses halaman `profil.php` tanpa harus menuliskan ekstensi `.php`.

Selanjutnya konfigurasi site diaktifkan dan konfigurasi default Nginx dinonaktifkan.

```bash
ln -sf /etc/nginx/sites-available/core /etc/nginx/sites-enabled/core
rm -f /etc/nginx/sites-enabled/default
```

Kemudian dilakukan pengecekan konfigurasi Nginx menggunakan:

```bash
nginx -t
```

Apabila konfigurasi benar, akan menghasilkan:

```text
syntax is ok
test is successful
```

Setelah itu Nginx dijalankan kembali.

```bash
service nginx restart
```

PHP-FPM juga dijalankan kembali untuk memastikan proses PHP dapat menerima request dari Nginx.

```bash
service php8.4-fpm restart
```

Verifikasi hostname dilakukan menggunakan DNS Master `prab`.

```bash
dig @192.226.1.2 core.K30.com
```

![](./assets/10-1-cek-resolve.png)

Selanjutnya dilakukan pengujian layanan web menggunakan `lynx` melalui hostname.

Pengujian halaman beranda:

```bash
lynx http://core.K30.com
```

![](./assets/10-2-browser-index.png)

Pengujian halaman profil:

```bash
lynx http://core.K30.com/profil
```

![](./assets/10-3-browser-profil.png)

Hasil pengujian menunjukkan bahwa `core.K30.com` berhasil mengakses halaman beranda dan halaman profil melalui Nginx. Halaman profil dapat diakses menggunakan URL `/profil` tanpa menuliskan ekstensi `.php`, sesuai dengan aturan routing yang diterapkan pada konfigurasi Nginx.

---

## 11. Konfigurasi Reverse Proxy dan Load Balancing

Pada tahap ini dilakukan konfigurasi **reverse proxy** dan **load balancing** pada dua gateway, yaitu Penny dan Abbey. Penny menggunakan Apache untuk meneruskan request menuju dua backend pada area vault, yaitu Obladi dan Desmond. Sementara itu, Abbey menggunakan Nginx untuk meneruskan request menuju dua backend pada area core, yaitu Oblada dan Molly.

Konfigurasi juga meneruskan informasi identitas client menggunakan header `Host` dan `X-Real-IP`. Pengujian dilakukan menggunakan hostname agar dapat memastikan konfigurasi DNS, reverse proxy, dan load balancing berjalan sesuai rancangan.

### 11.1 Konfigurasi Penny sebagai Reverse Proxy

Penny memiliki alamat IP `192.226.3.2` dan digunakan sebagai gateway menuju area vault.

Backend yang digunakan:

- Obladi: `192.226.1.4`
- Desmond: `192.226.1.5`

Pertama, dilakukan instalasi Apache dan module yang diperlukan untuk reverse proxy serta load balancing.

```bash
apt update
apt install apache2 -y

a2enmod proxy
a2enmod proxy_http
a2enmod proxy_balancer
a2enmod lbmethod_byrequests
a2enmod headers
```

Kemudian dibuat konfigurasi virtual host Penny pada `/etc/apache2/sites-available/penny-proxy.conf`.

```apache
<VirtualHost *:80>
    ServerName penny.K30.com

    ProxyPreserveHost On
    ProxyRequests Off

    <Proxy "balancer://vault">
        BalancerMember http://192.226.1.4
        BalancerMember http://192.226.1.5

        ProxySet lbmethod=byrequests
    </Proxy>

    ProxyPass / balancer://vault/
    ProxyPassReverse / balancer://vault/

    RequestHeader set X-Real-IP expr=%{REMOTE_ADDR}
</VirtualHost>
```

`ProxyPreserveHost On` digunakan agar hostname yang diterima oleh Penny tetap diteruskan ke backend melalui header `Host`.

Sementara itu, `RequestHeader set X-Real-IP expr=%{REMOTE_ADDR}` digunakan untuk meneruskan alamat IP asli client kepada backend melalui header `X-Real-IP`.

Backend vault dikonfigurasikan sebagai balancer dengan dua `BalancerMember`, yaitu Obladi dan Desmond. Metode `byrequests` digunakan untuk mendistribusikan request berdasarkan jumlah request yang diterima oleh masing-masing backend.

Selanjutnya virtual host diaktifkan dan konfigurasi default Apache dinonaktifkan.

```bash
a2ensite penny-proxy.conf
a2dissite 000-default.conf

service apache2 restart
```

### 11.2 Menyiapkan Backend Vault

Backend pada area vault terdiri dari Obladi dan Desmond. Keduanya menggunakan Apache sebagai web server.

Pada Obladi dibuat endpoint khusus `/backend/` untuk memudahkan pengujian distribusi request.

```bash
mkdir -p /arsip/backend
echo "VAULT BACKEND: OBLADI" > /arsip/backend/index.html
```

Pada Desmond dibuat endpoint yang sama dengan response berbeda.

```bash
mkdir -p /arsip/backend
echo "VAULT BACKEND: DESMOND" > /arsip/backend/index.html
```

Dengan demikian, request langsung ke masing-masing backend dapat dibedakan berdasarkan response yang diberikan.

```bash
curl http://192.226.1.4/backend/
curl http://192.226.1.5/backend/
```

Hasil yang diharapkan:

```text
VAULT BACKEND: OBLADI
```

dan:

```text
VAULT BACKEND: DESMOND
```

### 11.3 Konfigurasi Access Log pada Backend Vault

Untuk membuktikan bahwa Penny meneruskan header `Host` dan `X-Real-IP`, dibuat format log khusus pada backend Apache.

Konfigurasi berikut ditambahkan pada `/etc/apache2/apache2.conf` di Obladi dan Desmond.

```apache
LogFormat "%h | Host=%{Host}i | X-Real-IP=%{X-Real-IP}i | \"%r\" | Status=%>s" proxy_test
CustomLog /var/log/apache2/proxy_test.log proxy_test
```

Kemudian service dijalankan ulang.

```bash
service apache2 restart
```

Log dapat dipantau menggunakan:

```bash
tail -f /var/log/apache2/proxy_test.log
```

Setelah request dikirim melalui Penny, log backend dapat menunjukkan informasi seperti:

```text
192.226.3.2 | Host=penny.K30.com | X-Real-IP=192.226.4.2 | "GET /backend/ HTTP/1.1" | Status=200
```

IP `192.226.3.2` pada bagian awal merupakan IP Penny yang melakukan koneksi langsung ke backend. Sementara itu, `X-Real-IP=192.226.4.2` menunjukkan IP asli client yang melakukan request.

### 11.4 Konfigurasi Abbey sebagai Reverse Proxy

Abbey memiliki alamat IP `192.226.2.2` dan digunakan sebagai gateway menuju area core.

Backend yang digunakan:

- Oblada: `192.226.1.6`
- Molly: `192.226.1.7`

Pertama, dilakukan instalasi Nginx.

```bash
apt update
apt install nginx -y
```

Kemudian dibuat konfigurasi upstream dan reverse proxy pada `/etc/nginx/sites-available/abbey-proxy`.

```nginx
upstream core_backend {
    server 192.226.1.6;
    server 192.226.1.7;
}

server {
    listen 80;
    server_name abbey.K30.com;

    location / {
        proxy_pass http://core_backend;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

Konfigurasi tersebut membuat Abbey meneruskan request menuju backend Oblada dan Molly. Header `Host` diteruskan menggunakan `$host`, sedangkan alamat IP client diteruskan menggunakan `$remote_addr` melalui header `X-Real-IP`.

Virtual host kemudian diaktifkan.

```bash
ln -sf /etc/nginx/sites-available/abbey-proxy /etc/nginx/sites-enabled/abbey-proxy
rm -f /etc/nginx/sites-enabled/default

nginx -t
service nginx restart
```

Jika konfigurasi benar, hasil pemeriksaan Nginx adalah:

```text
syntax is ok
test is successful
```

### 11.5 Menyiapkan Backend Core

Pada Oblada dibuat endpoint `/backend/` sebagai endpoint pengujian.

```bash
mkdir -p /var/www/core/backend
echo "CORE BACKEND: OBLADA" > /var/www/core/backend/index.html
```

Pada Molly dibuat endpoint yang sama dengan response berbeda.

```bash
mkdir -p /var/www/core/backend
echo "CORE BACKEND: MOLLY" > /var/www/core/backend/index.html
```

Pengujian langsung terhadap kedua backend dilakukan menggunakan:

```bash
curl http://192.226.1.6/backend/
curl http://192.226.1.7/backend/
```

Hasil yang diharapkan:

```text
CORE BACKEND: OBLADA
```

dan:

```text
CORE BACKEND: MOLLY
```

### 11.6 Konfigurasi Access Log pada Backend Core

Pada backend Oblada dan Molly, dibuat format log khusus pada `/etc/nginx/nginx.conf`.

Pada bagian `http {}` ditambahkan:

```nginx
log_format proxy_test '$remote_addr | Host=$host | X-Real-IP=$http_x_real_ip | "$request" | Status=$status';
```

Kemudian pada server block `core.K30.com` ditambahkan:

```nginx
access_log /var/log/nginx/proxy_test.log proxy_test;
```

Setelah konfigurasi selesai, dilakukan pemeriksaan konfigurasi dan restart Nginx.

```bash
nginx -t
service nginx restart
```

Log dapat dipantau menggunakan:

```bash
tail -f /var/log/nginx/proxy_test.log
```

Contoh hasil ketika request berasal dari Alpha:

```text
192.226.4.2 | Host=abbey.K30.com | X-Real-IP=192.226.4.2 | "GET /backend/ HTTP/1.1" | Status=200
```

Hasil tersebut menunjukkan bahwa Abbey meneruskan hostname dan IP client asli ke backend core.

### 11.7 Pengujian Reverse Proxy dan Load Balancing

Pengujian dilakukan menggunakan hostname gateway, bukan IP address.

Untuk Penny:

```bash
curl http://penny.K30.com/backend/
```

Untuk Abbey:

```bash
curl http://abbey.K30.com/backend/
```

DNS juga diperiksa terlebih dahulu untuk memastikan hostname gateway mengarah ke IP yang sesuai.

```bash
dig +short penny.K30.com
dig +short abbey.K30.com
```

Hasil yang diharapkan:

```text
192.226.3.2
```

untuk Penny dan:

```text
192.226.2.2
```

untuk Abbey.

Selanjutnya dilakukan pengiriman beberapa request secara berulang untuk melihat distribusi request pada kedua backend.

```bash
for i in $(seq 1 20); do
    curl -s http://penny.K30.com/backend/
done
```

Untuk Abbey:

```bash
for i in $(seq 1 20); do
    curl -s http://abbey.K30.com/backend/
done
```

Response akan menunjukkan backend yang menangani request, misalnya:

```text
VAULT BACKEND: OBLADI
VAULT BACKEND: DESMOND
VAULT BACKEND: OBLADI
VAULT BACKEND: DESMOND
```

Sedangkan pada area core:

```text
CORE BACKEND: OBLADA
CORE BACKEND: MOLLY
CORE BACKEND: OBLADA
CORE BACKEND: MOLLY
```

Dengan demikian, request tidak hanya diteruskan ke satu server, tetapi dapat didistribusikan kepada kedua backend.

### 11.8 Pengujian Header Host dan X-Real-IP

Untuk memastikan header diteruskan dengan benar, dilakukan request dari Alpha.

```bash
curl http://penny.K30.com/backend/
```

Kemudian access log pada Obladi atau Desmond diperiksa:

```bash
tail -f /var/log/apache2/proxy_test.log
```

Contoh hasil:

```text
192.226.3.2 | Host=penny.K30.com | X-Real-IP=192.226.4.2 | "GET /backend/ HTTP/1.1" | Status=200
```

Hal yang sama dilakukan untuk Abbey:

```bash
curl http://abbey.K30.com/backend/
```

Kemudian log pada Oblada atau Molly diperiksa:

```bash
tail -f /var/log/nginx/proxy_test.log
```

Contoh hasil:

```text
192.226.2.2 | Host=abbey.K30.com | X-Real-IP=192.226.4.2 | "GET /backend/ HTTP/1.1" | Status=200
```

Dari hasil tersebut dapat diketahui bahwa:

- `Host=penny.K30.com` menunjukkan hostname request tetap diteruskan oleh Penny.
- `Host=abbey.K30.com` menunjukkan hostname request tetap diteruskan oleh Abbey.
- `X-Real-IP=192.226.4.2` menunjukkan alamat IP client asli berhasil diteruskan.
- IP pada bagian awal log merupakan alamat IP reverse proxy yang terhubung langsung ke backend.
- Status `200` menunjukkan request berhasil diproses oleh backend.

### 11.9 Hasil Konfigurasi

Berdasarkan pengujian, konfigurasi reverse proxy dan load balancing berhasil diterapkan pada kedua gateway. Penny menggunakan Apache sebagai reverse proxy menuju Obladi dan Desmond, sedangkan Abbey menggunakan Nginx sebagai reverse proxy menuju Oblada dan Molly.

Request ke `penny.K30.com` dapat diteruskan ke backend area vault dan request ke `abbey.K30.com` dapat diteruskan ke backend area core. Distribusi request dapat diamati melalui response masing-masing backend dan access log.

Selain itu, header `Host` dan `X-Real-IP` berhasil diteruskan sehingga backend dapat mengetahui hostname yang digunakan pada request serta alamat IP asli client.

Hasil verifikasi:

![](./assets/11-1-verifikasi-proxy-balancer.png)

![](./assets/11-2-verifikasi-proxy-balancer.png)

---

## 12 Memberikan Credential Untuk Admin

### 12.1 setup cred di penny
```c
htpasswd -c /etc/apache2/.htpasswd prabs
# dengan password pakar_pinter_jadi_gob***
```

### 12.2 Update config apache

> tambahin ini:

```c
<Location "/admin">
    AuthType Basic
    AuthName "Restricted Area"
    AuthUserFile /etc/apache2/.htpasswd
    Require user prabs
</Location>
```

```c
cat > /etc/apache2/sites-available/penny-proxy.conf <<'EOF'
<VirtualHost *:80>

    ServerName penny.K30.com

    ProxyPreserveHost On
    ProxyRequests Off

    <Proxy "balancer://vault">
        BalancerMember http://192.226.1.4
        BalancerMember http://192.226.1.5

        ProxySet lbmethod=byrequests
    </Proxy>

    <Location "/admin">
        AuthType Basic
        AuthName "Restricted Area"
        AuthUserFile /etc/apache2/.htpasswd
        Require user prabs
    </Location>

    ProxyPass / balancer://vault/
    ProxyPassReverse / balancer://vault/

    RequestHeader set X-Real-IP expr=%{REMOTE_ADDR}

</VirtualHost>
EOF
```

### 12.3 Restart service

```c
service apache2 restart
```

### 12.4 Tambahkan asset admin

```c
cat > /var/www/html/admin <<'EOF'
<!DOCTYPE html>
<html>
<body>
    <h1>Secret Admin Area</h1>
    <p>Authenticated successfully.</p>
</body>
</html>
EOF
```

### Test

> unauthorize

```c
curl -i http://192.226.3.2/admin
```

> authorize

```c
curl -i -u 'prabs:pakar_pinter_jadi_gob***' http://192.226.3.2/admin
```

---

## 13. Setting Agar menggunakan canonical name

### 13.1 Penny

ubah config apache menjadi
```c
<VirtualHost *:80>
    ServerName penny.K30.com
    ServerAlias 192.226.3.2

    Redirect permanent / http://www.K30.com/
</VirtualHost>

<VirtualHost *:80>
    ServerName www.K30.com

    ProxyPreserveHost On
    ProxyRequests Off

    <Proxy "balancer://vault">
        BalancerMember http://192.226.1.4
        BalancerMember http://192.226.1.5
        ProxySet lbmethod=byrequests
    </Proxy>

    <Location "/admin">
        AuthType Basic
        AuthName "Restricted Area"
        AuthUserFile /etc/apache2/.htpasswd
        Require user prabs
    </Location>

    ProxyPass / balancer://vault/
    ProxyPassReverse / balancer://vault/

    RequestHeader set X-Real-IP expr=%{REMOTE_ADDR}

</VirtualHost>
```

> bikin virtualhost baru, kalo resolve penny.K30.com atau IP nya maka return 301, kalo resolve www.K30.com return normal

### 13.2 Abbey

ubah config nginx menjadi
```c
upstream core_backend {
    server 192.226.1.6;
    server 192.226.1.7;
}

server {
    listen 80 default_server;

    server_name abbey.K30.com;

    return 302 http://static.K30.com$request_uri;
}

server {
    listen 80;

    server_name static.K30.com;

    location / {
        proxy_pass http://core_backend;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```
> kalo resolve abbey.K30.com atau IP nya, maka 302, kalo static.K30.com kaya awal

---

## 14 Membuat logger menampilkan IP client yang mengaksesnya
### 14.1 Flow 
- client request web
- DNS resolve name ke reverse proxy
- reverse proxy capture IP Client
- reverse prxy meneruskan request ke backend, dan menyimpan log IP Client di backend 

### 14.2 setup backend apache
- aktifkan remoteip
```c
a2enmod remoteip
```
- buat config untuk mengambil X-Real-IP
```c
cat > /etc/apache2/conf-available/remoteip.conf <<'EOF'
RemoteIPHeader X-Real-IP
RemoteIPTrustedProxy 192.226.3.2
EOF
```
- run remoteip
```c
a2enconf remoteip
apache2ctl configtest
service apache2 restart
```

### 14.3 setup backend nginx
- tambahkan
```c
set_real_ip_from 192.226.2.2;
real_ip_header X-Real-IP;
```
di `/etc/nginx/sites-available/core`

- tambahkan 
```c
log_format main '$remote_addr - $remote_user [$time_local] '
                    '"$request" $status $body_bytes_sent '
                    '"$http_referer" "$http_user_agent"';

        access_log /var/log/nginx/access.log main;
```
di dalam http di `/etc/nginx/nginx.conf`

- cek log
```c
tail -n 10 /var/log/apache2/access.log #buat di apache
tail -n 10 /var/log/nginx/access.log #buat di nginx
```
---

## 15. Bikin jalur lain
### 15.1 Bikin eternal di apache
1. install dan activate php nya
```c
apt install php8.4-fpm -y
mkdir -p /var/www/eternal
service php8.4-fpm start
service php8.4-fpm status
```
2. bikin php sederhana
```c
cat > /var/www/eternal/index.php <<'EOF'
<?php
echo "<h1>Eternal - Penny</h1>";
echo "<p>PHP berhasil dirender.</p>";
echo "<p>PHP Version: " . PHP_VERSION . "</p>";
?>
EOF
```
3. ubah config apache nya
```c
cat > /etc/apache2/sites-available/penny-proxy.conf <<'EOF'
<VirtualHost *:80>
    ServerName penny.K30.com
    ServerAlias 192.226.3.2

    Redirect permanent / http://www.K30.com/
</VirtualHost>

<VirtualHost *:80>
    ServerName www.K30.com

    ProxyPreserveHost On
    ProxyRequests Off

    Alias /eternal /var/www/eternal

    <Directory /var/www/eternal>
        Options Indexes FollowSymLinks
        AllowOverride None
        Require all granted
        DirectoryIndex index.php index.html
    </Directory>

    <FilesMatch "\.php$">
        SetHandler "proxy:unix:/run/php/php8.4-fpm.sock|fcgi://localhost/"
    </FilesMatch>

    ProxyPass /eternal !

    <Proxy "balancer://vault">
        BalancerMember http://192.226.1.4
        BalancerMember http://192.226.1.5
        ProxySet lbmethod=byrequests
    </Proxy>

    ProxyPass / balancer://vault/
    ProxyPassReverse / balancer://vault/
</VirtualHost>
EOF
```
> yang diubah:
```c
    Alias /eternal /var/www/eternal

    <Directory /var/www/eternal>
        Options Indexes FollowSymLinks
        AllowOverride None
        Require all granted
        DirectoryIndex index.php index.html
    </Directory>

    <FilesMatch "\.php$">
        SetHandler "proxy:unix:/run/php/php8.4-fpm.sock|fcgi://localhost/"
    </FilesMatch>

    ProxyPass /eternal !
```

4. restart service
```c
a2enmod proxy_fcgi
apache2ctl configtest
service apache2 restart
```

### 15.2 Bikin orion di nginx
1. bikin assetnya dulu
```c
mkdir -p /var/www/orion

cat > /var/www/orion/index.html <<'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Orion</title>
</head>
<body>
    <h1>Orion - Abbey</h1>
    <p>Static content berhasil disajikan.</p>
</body>
</html>
EOF
```
2. ubah config nginx nya
```c
cat > /etc/nginx/sites-available/abbey-proxy <<'EOF'
upstream core_backend {
    server 192.226.1.6;
    server 192.226.1.7;
}

server {
    listen 80 default_server;

    server_name abbey.K30.com;

    return 302 http://static.K30.com$request_uri;
}

server {
    listen 80;
    server_name static.K30.com;

    # Jalur khusus Orion - LOCAL STATIC
    location = /orion {
        return 301 /orion/;
    }

    location /orion/ {
        alias /var/www/orion/;
        index index.html;
    }

    # Request lainnya tetap ke Oblada/Molly
    location / {
        proxy_pass http://core_backend;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF
```
> yang diubah:
```c
    location = /orion {
        return 301 /orion/;
    }

    location /orion/ {
        alias /var/www/orion/;
        index index.html;
    }
```

---

## 16 Stress Test
1. install dulu apache utils nya `install apache2-utils`
2. pake ApacheBench buat stress test nya
```c
ab -n 250 -c 10 http://static.K30.com/
ab -n 250 -c 10 http://www.K30.com/
```

---

## 17. Tambah TXT
1. tambahin 
```c
alpha	IN	TXT	"alpha"
beta	IN	TXT	"beta"
gamma	IN	TXT	"gamma"
delta	IN	TXT	"delta"
epsilon	IN	TXT	"epsilon"
```
2. edit waktu `@       IN      SOA`
dari `2026092903` ke `2026092904`
3. reload
`service bind9 reload`
4. di alpha tes:
```c
dig alpha.K30.com TXT +short
dig beta.K30.com TXT +short
dig gamma.K30.com TXT +short
dig delta.K30.com TXT +short
dig epsilon.K30.com TXT +short
```

---

## 18. Ubah DNS Abbey + TTL Cache
### 18.1 Set TTL 15 detik
1. di Prab edit `/etc/bind/K30/K30.com`, ubah record Abbey jadi
```c
abbey   15   IN   A   192.226.2.2
```

2. naikkan serial SOA, lalu reload
```c
named-checkzone K30.com /etc/bind/K30/K30.com
service bind9 reload
```

3. di Alpha bersihkan cache lalu query untuk mengisi cache dengan IP lama
```c
rndc flush
dig @127.0.0.1 abbey.K30.com A
```
> harus dapat `192.226.2.2` dengan TTL maksimal 15

### 18.2 Ubah IP Abbey
1. secepatnya ubah record di Prab ke IP fiktif
```c
abbey   15   IN   A   192.226.2.23
```

2. naikkan lagi serial SOA dan reload
```c
named-checkzone K30.com /etc/bind/K30/K30.com
service bind9 reload
```

3. pastikan Tedd sudah sinkron
```c
dig @192.226.1.2 K30.com SOA +short
dig @192.226.1.3 K30.com SOA +short
```

### 18.3 Tes 3 fase
**Fase 1 - sebelum perubahan**
```c
dig @127.0.0.1 abbey.K30.com A
```
> hasil: `192.226.2.2`

**Fase 2 - setelah perubahan tetapi belum 15 detik**
```c
dig @127.0.0.1 abbey.K30.com A
```
> masih `192.226.2.2` karena cache

**Fase 3 - setelah TTL habis**
```c
sleep 16
dig @127.0.0.1 abbey.K30.com A
```
> hasil berubah menjadi `192.226.2.23`

---

## 19. CNAME Outbound ke BadSSL
### 19.1 Tambah CNAME
1. di Prab tambahkan ke `/etc/bind/K30/K30.com`
```c
outbound    IN    CNAME    http.badssl.com.
```

2. naikkan serial SOA lalu reload
```c
named-checkzone K30.com /etc/bind/K30/K30.com
service bind9 reload
```

3. cek dari Alpha
```c
dig @127.0.0.1 outbound.K30.com
```
> harus menunjukkan `outbound.K30.com` CNAME ke `http.badssl.com`

### 19.2 Tes curl
```c
curl http://outbound.K30.com/
curl http://http.badssl.com/
```

> Pada jaringan praktikum, `outbound.K30.com` terkena web filter berdasarkan HTTP Host header. Untuk membuktikan konten tujuannya sama:
```c
curl -H 'Host: http.badssl.com' http://outbound.K30.com/
```
> hasilnya sama dengan halaman `http.badssl.com`

---

## 20. Final Check + Autostart
### 20.1 Kembalikan konfigurasi nomor 18
1. di Prab kembalikan IP Abbey ke IP asli
```c
abbey   IN   A   192.226.2.2
```

2. naikkan serial SOA dan reload
```c
named-checkzone K30.com /etc/bind/K30/K30.com
service bind9 reload
```

3. pastikan Prab dan Tedd sudah kembali normal
```c
dig @192.226.1.2 abbey.K30.com A +short
dig @192.226.1.3 abbey.K30.com A +short
```
> keduanya harus `192.226.2.2`

### 20.2 Aktifkan autostart service
**Prab + Tedd**
```c
update-rc.d bind9 defaults
```

**Penny + Obladi + Desmond**
```c
update-rc.d apache2 defaults
```

**Penny**
```c
update-rc.d php8.4-fpm defaults
```

**Abbey**
```c
update-rc.d nginx defaults
```

**Oblada + Molly**
```c
update-rc.d nginx defaults
update-rc.d php8.4-fpm defaults
```

**Alpha**
```c
update-rc.d named defaults
```

### 20.3 Final test
1. cek DNS
```c
dig www.K30.com
dig static.K30.com
dig outbound.K30.com
dig alpha.K30.com TXT +short
dig abbey.K30.com A +short
```

2. cek web
```c
curl http://www.K30.com/
curl http://static.K30.com/
curl http://www.K30.com/eternal/
curl http://static.K30.com/orion/
```

3. cek service di masing-masing node
```c
service bind9 status
service apache2 status
service nginx status
service php8.4-fpm status
```
> jalankan sesuai service yang memang digunakan node tersebut

4. restart node dan ulangi pengecekan
> semua service harus otomatis hidup dan seluruh konfigurasi sebelumnya tetap berjalan.