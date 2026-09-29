#!/bin/bash

echo "=========================================="
echo "    Setup Nginx Reverse Proxy - Abbey"
echo "=========================================="

echo "[1] Update repository..."
apt update

echo "[2] Install Nginx..."
apt install nginx -y

echo "[3] Membuat konfigurasi reverse proxy..."

cat > /etc/nginx/sites-available/abbey-proxy <<'EOF'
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
EOF

echo "[4] Mengaktifkan konfigurasi..."

ln -sf /etc/nginx/sites-available/abbey-proxy \
       /etc/nginx/sites-enabled/abbey-proxy

rm -f /etc/nginx/sites-enabled/default

echo "[5] Mengecek konfigurasi Nginx..."

nginx -t

echo "[6] Restart Nginx..."

service nginx restart

echo ""
echo "=========================================="
echo "   Konfigurasi Abbey selesai!"
echo "=========================================="
echo ""
echo "Hostname : abbey.K30.com"
echo "Backend  :"
echo "  - 192.226.1.6 (Oblada)"
echo "  - 192.226.1.7 (Molly)"
echo ""