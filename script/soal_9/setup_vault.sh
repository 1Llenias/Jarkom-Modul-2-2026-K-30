#!/bin/bash

DOMAIN="vault.K30.com"
ARCHIVE_DIR="/arsip"
CONF_FILE="/etc/apache2/sites-available/vault.conf"

echo "=========================================="
echo "   Konfigurasi Web Statis $DOMAIN"
echo "=========================================="

# 1. Update dan install Apache
echo "[1] Installing Apache..."
apt update
apt install apache2 -y

# 2. Membuat folder /arsip
echo "[2] Creating $ARCHIVE_DIR..."
mkdir -p "$ARCHIVE_DIR"

# 3. Membuat file dan folder contoh
echo "[3] Creating archive files..."
touch "$ARCHIVE_DIR/dokumen1.txt"
touch "$ARCHIVE_DIR/dokumen2.txt"
touch "$ARCHIVE_DIR/laporan.pdf"
mkdir -p "$ARCHIVE_DIR/data"

echo "Dokumen arsip pertama" > "$ARCHIVE_DIR/dokumen1.txt"
echo "Dokumen arsip kedua" > "$ARCHIVE_DIR/dokumen2.txt"

# 4. Mengaktifkan module autoindex
echo "[4] Enabling Apache autoindex..."
a2enmod autoindex

# 5. Membuat Virtual Host
echo "[5] Creating Virtual Host configuration..."

cat > "$CONF_FILE" <<EOF
<VirtualHost *:80>
    ServerName $DOMAIN

    DocumentRoot $ARCHIVE_DIR

    <Directory $ARCHIVE_DIR>
        Options Indexes
        AllowOverride None
        Require all granted
    </Directory>
</VirtualHost>
EOF

# 6. Mengaktifkan site vault
echo "[6] Enabling $DOMAIN site..."
a2ensite vault.conf

# 7. Menonaktifkan default site
echo "[7] Disabling default Apache site..."
a2dissite 000-default.conf

# 8. Mengecek konfigurasi Apache
echo "[8] Checking Apache configuration..."
apache2ctl configtest

if [ $? -ne 0 ]; then
    echo "ERROR: Konfigurasi Apache tidak valid!"
    exit 1
fi

# 9. Restart Apache
echo "[9] Restarting Apache..."
service apache2 restart

if [ $? -ne 0 ]; then
    echo "ERROR: Apache gagal dijalankan!"
    exit 1
fi

# 10. Menampilkan status
echo ""
echo "=========================================="
echo "Konfigurasi berhasil!"
echo "=========================================="
echo "Domain       : $DOMAIN"
echo "DocumentRoot : $ARCHIVE_DIR"
echo "Directory    : Indexes / Autoindex"
echo ""
echo "Isi folder:"
ls -lah "$ARCHIVE_DIR"
echo ""
echo "Status Apache:"
service apache2 status --no-pager