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