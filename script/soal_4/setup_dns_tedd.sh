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