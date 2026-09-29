#!/bin/bash

echo "=========================================="
echo " SETUP BACKEND OBLADA"
echo " Nginx + Proxy Test Log"
echo "=========================================="

apt update
apt install nginx -y

echo ""
echo "[1] Membuat endpoint backend..."

mkdir -p /var/www/core/backend

echo "CORE BACKEND: OBLADA" > /var/www/core/backend/index.html

echo "Backend Oblada berhasil dibuat:"
cat /var/www/core/backend/index.html

echo ""
echo "[2] Menambahkan format log Nginx..."

if ! grep -q 'log_format proxy_test' /etc/nginx/nginx.conf; then
    sed -i '/http {/a\    log_format proxy_test '\''$remote_addr | Host=$host | X-Real-IP=$http_x_real_ip | "$request" | Status=$status'\'';' /etc/nginx/nginx.conf
fi

echo ""
echo "[3] Mengaktifkan access log proxy_test..."

CORE_CONFIG="/etc/nginx/sites-available/core"

if [ ! -f "$CORE_CONFIG" ]; then
    echo "ERROR: $CORE_CONFIG tidak ditemukan!"
    exit 1
fi

if ! grep -q 'proxy_test.log' "$CORE_CONFIG"; then
    sed -i '/server_name core.K30.com;/a\    access_log /var/log/nginx/proxy_test.log proxy_test;' "$CORE_CONFIG"
fi

echo ""
echo "[4] Mengecek konfigurasi Nginx..."

nginx -t

if [ $? -ne 0 ]; then
    echo "ERROR: Konfigurasi Nginx bermasalah!"
    exit 1
fi

echo ""
echo "[5] Restart Nginx..."

service nginx restart

echo ""
echo "=========================================="
echo " SETUP OBLADA SELESAI"
echo "=========================================="
echo ""
echo "Test langsung:"
echo "curl http://192.226.1.6/backend/"
echo ""
echo "Monitor log:"
echo "tail -f /var/log/nginx/proxy_test.log"