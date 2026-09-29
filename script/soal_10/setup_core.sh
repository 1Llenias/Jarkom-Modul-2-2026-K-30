#!/bin/bash

DOMAIN="core.K30.com"
WEB_ROOT="/var/www/core"
NGINX_CONF="/etc/nginx/sites-available/core"
PHP_SERVICE="php8.4-fpm"
PHP_SOCKET="/run/php/php8.4-fpm.sock"

echo "=========================================="
echo " Konfigurasi Web Dinamis $DOMAIN"
echo "=========================================="

# 1. Update dan install package
echo "[1] Installing Nginx dan PHP-FPM..."

apt update
apt install nginx php8.4-fpm php8.4-cli -y

# 2. Jalankan PHP-FPM
echo "[2] Starting PHP-FPM..."

service "$PHP_SERVICE" start

if [ $? -ne 0 ]; then
    echo "ERROR: PHP-FPM gagal dijalankan!"
    exit 1
fi

# 3. Cek socket PHP-FPM
echo "[3] Checking PHP-FPM socket..."

if [ ! -S "$PHP_SOCKET" ]; then
    echo "ERROR: Socket PHP-FPM tidak ditemukan:"
    echo "$PHP_SOCKET"
    exit 1
fi

echo "PHP-FPM socket ditemukan:"
echo "$PHP_SOCKET"

# 4. Membuat web root
echo "[4] Creating web directory..."

mkdir -p "$WEB_ROOT"

# 5. Membuat halaman utama
echo "[5] Creating homepage..."

cat > "$WEB_ROOT/index.php" <<'EOF'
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
EOF

# 6. Membuat halaman profil
echo "[6] Creating profile page..."

cat > "$WEB_ROOT/profil.php" <<'EOF'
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
EOF

# 7. Membuat konfigurasi Nginx
echo "[7] Creating Nginx configuration..."

cat > "$NGINX_CONF" <<EOF
server {
    listen 80;
    server_name $DOMAIN;

    root $WEB_ROOT;
    index index.php index.html;

    location / {
        try_files \$uri \$uri/ /index.php?\$query_string;
    }

    location /profil {
        try_files \$uri /profil.php?\$query_string;
    }

    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:$PHP_SOCKET;
    }
}
EOF

# 8. Aktifkan konfigurasi
echo "[8] Enabling Core site..."

ln -sf "$NGINX_CONF" /etc/nginx/sites-enabled/core

# 9. Hapus default site
echo "[9] Disabling default site..."

rm -f /etc/nginx/sites-enabled/default

# 10. Cek konfigurasi Nginx
echo "[10] Checking Nginx configuration..."

nginx -t

if [ $? -ne 0 ]; then
    echo "ERROR: Konfigurasi Nginx tidak valid!"
    exit 1
fi

# 11. Restart PHP-FPM
echo "[11] Restarting PHP-FPM..."

service "$PHP_SERVICE" restart

# 12. Restart Nginx
echo "[12] Restarting Nginx..."

service nginx restart

if [ $? -ne 0 ]; then
    echo "ERROR: Nginx gagal dijalankan!"
    exit 1
fi

echo ""
echo "=========================================="
echo " Konfigurasi berhasil!"
echo "=========================================="

echo "Domain       : $DOMAIN"
echo "Web Root     : $WEB_ROOT"
echo "PHP-FPM      : $PHP_SERVICE"
echo "PHP Socket   : $PHP_SOCKET"

echo ""
echo "URL pengujian:"
echo "http://$DOMAIN"
echo "http://$DOMAIN/profil"

echo ""
echo "Status PHP-FPM:"
service "$PHP_SERVICE" status --no-pager

echo ""
echo "Status Nginx:"
service nginx status --no-pager