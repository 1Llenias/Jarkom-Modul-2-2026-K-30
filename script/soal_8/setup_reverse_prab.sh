#!/bin/bash

BIND_DIR="/etc/bind"
ZONE_DIR="/etc/bind/K30"
CONF_FILE="/etc/bind/named.conf.local"

PRAB_IP="192.226.1.2"
TEDD_IP="192.226.1.3"

SERIAL="2026092901"

mkdir -p "$ZONE_DIR"


echo "=== Creating named.conf.local ==="

cat > "$CONF_FILE" <<EOF
zone "K30.com" {
    type master;
    file "/etc/bind/K30/K30.com";
    notify yes;
    also-notify { $TEDD_IP; };
    allow-transfer { $TEDD_IP; };
};

zone "1.226.192.in-addr.arpa" {
    type master;
    file "/etc/bind/K30/1.226.192.in-addr.arpa";
    notify yes;
    also-notify { $TEDD_IP; };
    allow-transfer { $TEDD_IP; };
};

zone "2.226.192.in-addr.arpa" {
    type master;
    file "/etc/bind/K30/2.226.192.in-addr.arpa";
    notify yes;
    also-notify { $TEDD_IP; };
    allow-transfer { $TEDD_IP; };
};

zone "3.226.192.in-addr.arpa" {
    type master;
    file "/etc/bind/K30/3.226.192.in-addr.arpa";
    notify yes;
    also-notify { $TEDD_IP; };
    allow-transfer { $TEDD_IP; };
};
EOF


echo "=== Creating reverse zone 1 ==="

cat > "$ZONE_DIR/1.226.192.in-addr.arpa" <<EOF
\$TTL 86400

@   IN  SOA     prab.K30.com. root.K30.com. (
                $SERIAL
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
EOF


echo "=== Creating reverse zone 2 ==="

cat > "$ZONE_DIR/2.226.192.in-addr.arpa" <<EOF
\$TTL 86400

@   IN  SOA     prab.K30.com. root.K30.com. (
                $SERIAL
                3600
                1800
                604800
                86400
)

    IN  NS      prab.K30.com.
    IN  NS      tedd.K30.com.

2   IN  PTR     abbey.K30.com.
EOF


echo "=== Creating reverse zone 3 ==="

cat > "$ZONE_DIR/3.226.192.in-addr.arpa" <<EOF
\$TTL 86400

@   IN  SOA     prab.K30.com. root.K30.com. (
                $SERIAL
                3600
                1800
                604800
                86400
)

    IN  NS      prab.K30.com.
    IN  NS      tedd.K30.com.

2   IN  PTR     penny.K30.com.
EOF


echo
echo "=== Checking named.conf.local ==="

if ! named-checkconf "$CONF_FILE"; then
    echo "ERROR: named-checkconf FAILED!"
    exit 1
fi

echo "named-checkconf: OK"


echo
echo "=== Checking reverse zones ==="

named-checkzone \
    "1.226.192.in-addr.arpa" \
    "$ZONE_DIR/1.226.192.in-addr.arpa" || exit 1

named-checkzone \
    "2.226.192.in-addr.arpa" \
    "$ZONE_DIR/2.226.192.in-addr.arpa" || exit 1

named-checkzone \
    "3.226.192.in-addr.arpa" \
    "$ZONE_DIR/3.226.192.in-addr.arpa" || exit 1


echo
echo "=== Restarting BIND9 ==="

if ! service bind9 restart; then
    echo "ERROR: Failed to restart BIND9!"
    exit 1
fi


echo
echo "=========================================="
echo " REVERSE DNS MASTER BERHASIL DISETUP"
echo "=========================================="
echo
echo "Master : $PRAB_IP"
echo "Slave  : $TEDD_IP"
echo
echo "Reverse zones:"
echo "1.226.192.in-addr.arpa"
echo "2.226.192.in-addr.arpa"
echo "3.226.192.in-addr.arpa"
echo
echo "PTR:"
echo "192.226.1.4 -> vault.K30.com"
echo "192.226.1.5 -> vault.K30.com"
echo "192.226.1.6 -> core.K30.com"
echo "192.226.1.7 -> core.K30.com"
echo "192.226.2.2 -> abbey.K30.com"
echo "192.226.3.2 -> penny.K30.com"