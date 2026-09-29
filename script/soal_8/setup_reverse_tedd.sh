#!/bin/bash

CONF_FILE="/etc/bind/named.conf.local"

PRAB_IP="192.226.1.2"


echo "=== Creating named.conf.local ==="

cat > "$CONF_FILE" <<EOF
zone "K30.com" {
    type secondary;
    primaries { $PRAB_IP; };
    file "/var/cache/bind/K30.com";
};

zone "1.226.192.in-addr.arpa" {
    type secondary;
    primaries { $PRAB_IP; };
    file "/var/cache/bind/1.226.192.in-addr.arpa";
};

zone "2.226.192.in-addr.arpa" {
    type secondary;
    primaries { $PRAB_IP; };
    file "/var/cache/bind/2.226.192.in-addr.arpa";
};

zone "3.226.192.in-addr.arpa" {
    type secondary;
    primaries { $PRAB_IP; };
    file "/var/cache/bind/3.226.192.in-addr.arpa";
};
EOF


echo
echo "=== Checking BIND configuration ==="

if ! named-checkconf "$CONF_FILE"; then
    echo "ERROR: named-checkconf FAILED!"
    exit 1
fi

echo "named-checkconf: OK"


echo
echo "=== Checking /var/cache/bind ==="

mkdir -p /var/cache/bind

chown bind:bind /var/cache/bind
chmod 775 /var/cache/bind

echo "/var/cache/bind: OK"


echo
echo "=== Restarting BIND9 ==="

if ! service bind9 restart; then
    echo "ERROR: Failed to restart BIND9!"
    exit 1
fi


echo
echo "=== Requesting zone transfer from Prab ==="

rndc retransfer 1.226.192.in-addr.arpa
rndc retransfer 2.226.192.in-addr.arpa
rndc retransfer 3.226.192.in-addr.arpa


echo
echo "=========================================="
echo " TEDD REVERSE DNS SECONDARY READY"
echo "=========================================="
echo
echo "Primary : $PRAB_IP"
echo
echo "Secondary zones:"
echo "1.226.192.in-addr.arpa"
echo "2.226.192.in-addr.arpa"
echo "3.226.192.in-addr.arpa"
echo
echo "Zone files:"
echo "/var/cache/bind/1.226.192.in-addr.arpa"
echo "/var/cache/bind/2.226.192.in-addr.arpa"
echo "/var/cache/bind/3.226.192.in-addr.arpa"