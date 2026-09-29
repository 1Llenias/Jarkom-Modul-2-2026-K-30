#!/bin/bash

echo "=========================================="
echo "   Setup Apache Reverse Proxy - Penny"
echo "=========================================="

echo "[1] Update repository..."
apt update

echo "[2] Install Apache..."
apt install apache2 -y

echo "[3] Mengaktifkan module Apache..."

a2enmod proxy
a2enmod proxy_http
a2enmod proxy_balancer
a2enmod lbmethod_byrequests
a2enmod headers

echo "[4] Membuat konfigurasi reverse proxy..."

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

    ProxyPass / balancer://vault/
    ProxyPassReverse / balancer://vault/

    RequestHeader set X-Real-IP expr=%{REMOTE_ADDR}

</VirtualHost>
EOF

echo "[5] Mengaktifkan virtual host..."

a2ensite penny-proxy.conf
a2dissite 000-default.conf

echo "[6] Mengecek konfigurasi Apache..."

apache2ctl configtest

echo "[7] Restart Apache..."

service apache2 restart

echo ""
echo "=========================================="
echo "   Konfigurasi Penny selesai!"
echo "=========================================="
echo ""
echo "Hostname : penny.K30.com"
echo "Backend  :"
echo "  - 192.226.1.4 (Obladi)"
echo "  - 192.226.1.5 (Desmond)"
echo ""