#!/bin/bash

echo "=========================================="
echo " SETUP BACKEND DESMOND"
echo " Apache + Proxy Test Log"
echo "=========================================="

apt update
apt install apache2 -y

echo ""
echo "[1] Membuat endpoint backend..."

mkdir -p /arsip/backend

echo "VAULT BACKEND: DESMOND" > /arsip/backend/index.html

echo "Backend Desmond berhasil dibuat:"
cat /arsip/backend/index.html

echo ""
echo "[2] Konfigurasi access log..."

if ! grep -q 'LogFormat.*proxy_test' /etc/apache2/apache2.conf; then
cat >> /etc/apache2/apache2.conf <<'EOF'

# Log khusus Reverse Proxy
LogFormat "%h | Host=%{Host}i | X-Real-IP=%{X-Real-IP}i | \"%r\" | Status=%>s" proxy_test
EOF
fi

if ! grep -q 'proxy_test.log' /etc/apache2/apache2.conf; then
cat >> /etc/apache2/apache2.conf <<'EOF'
CustomLog /var/log/apache2/proxy_test.log proxy_test
EOF
fi

echo ""
echo "[3] Mengecek konfigurasi Apache..."

apache2ctl configtest

if [ $? -ne 0 ]; then
    echo "ERROR: Konfigurasi Apache bermasalah!"
    exit 1
fi

echo ""
echo "[4] Restart Apache..."

service apache2 restart

echo ""
echo "=========================================="
echo " SETUP DESMOND SELESAI"
echo "=========================================="
echo ""
echo "Test langsung:"
echo "curl http://192.226.1.5/backend/"
echo ""
echo "Monitor log:"
echo "tail -f /var/log/apache2/proxy_test.log"