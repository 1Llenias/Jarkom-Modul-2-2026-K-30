#!/bin/bash

DOMAIN="K30.com"
ZONE_FILE="/etc/bind/K30/K30.com"

PRAB_IP="192.226.1.2"
TEDD_IP="192.226.1.3"
PENNY_IP="192.226.3.2"

ALPHA_IP="192.226.4.2"
BETA_IP="192.226.4.3"
GAMMA_IP="192.226.4.4"

DELTA_IP="192.226.5.2"
EPSILON_IP="192.226.5.3"

ABBEY_IP="192.226.2.2"

OBLADI_IP="192.226.1.4"
DESMOND_IP="192.226.1.5"
OBLADA_IP="192.226.1.6"
MOLLY_IP="192.226.1.7"

FORWARDER="192.168.122.1"

SERIAL="2026092903"

TTL="86400"
REFRESH="3600"
RETRY="1800"
EXPIRE="604800"
MINIMUM="86400"


echo "=== Adding New Records  ==="

cat > "$ZONE_FILE" <<EOF
\$TTL $TTL

@       IN      SOA     prab.$DOMAIN. root.$DOMAIN. (
                        $SERIAL
                        $REFRESH
                        $RETRY
                        $EXPIRE
                        $MINIMUM
)

@       IN      NS      prab.$DOMAIN.
@       IN      NS      tedd.$DOMAIN.

prab    IN      A       $PRAB_IP
tedd    IN      A       $TEDD_IP

@       IN      A       $PENNY_IP

alpha   IN      A       $ALPHA_IP
beta    IN      A       $BETA_IP
gamma   IN      A       $GAMMA_IP

delta   IN      A       $DELTA_IP
epsilon IN      A       $EPSILON_IP

abbey   IN      A       $ABBEY_IP
penny   IN      A       $PENNY_IP

obladi  IN      A       $OBLADI_IP
desmond IN      A       $DESMOND_IP
oblada  IN      A       $OBLADA_IP
molly   IN      A       $MOLLY_IP

vault   IN      A       $OBLADI_IP
vault   IN      A       $DESMOND_IP

core    IN      A       $OBLADA_IP
core    IN      A       $MOLLY_IP

www     IN      CNAME   penny.$DOMAIN.
static  IN      CNAME   abbey.$DOMAIN.
EOF


echo
echo "=== Checking BIND configuration ==="

if ! named-checkconf; then
    echo "ERROR: named-checkconf FAILED!"
    exit 1
fi

echo "named-checkconf: OK"


echo
echo "=== Checking zone ==="

if ! named-checkzone "$DOMAIN" "$ZONE_FILE"; then
    echo "ERROR: named-checkzone FAILED!"
    exit 1
fi

echo "named-checkzone: OK"


echo
echo "=== Restarting BIND9 ==="

if ! service bind9 restart; then
    echo "ERROR: Failed to restart BIND9!"
    exit 1
fi

echo "BIND9 restarted successfully."


echo
echo "=========================================="
echo "        DETAIL UPDATE KONFIGURASI"
echo "=========================================="
echo
echo "vault.$DOMAIN"
echo "  -> $OBLADI_IP (obladi)"
echo "  -> $DESMOND_IP (desmond)"
echo
echo "core.$DOMAIN"
echo "  -> $OBLADA_IP (oblada)"
echo "  -> $MOLLY_IP (molly)"
echo
echo "www.$DOMAIN"
echo "  -> penny.$DOMAIN"
echo
echo "static.$DOMAIN"
echo "  -> abbey.$DOMAIN"
echo
echo "Serial: $SERIAL"
echo
echo "=== Test ==="
echo "dig @$PENNY_IP vault.$DOMAIN"
echo "dig @$PENNY_IP core.$DOMAIN"
echo "dig @$PENNY_IP www.$DOMAIN"
echo "dig @$PENNY_IP static.$DOMAIN"