#!/bin/bash
cat > /etc/bind/K30/K30.com << 'EOF'
$TTL 86400

@       IN      SOA     prab.K30.com. root.K30.com. (
                        2026092905
                        3600
                        1800
                        604800
                        86400
)

@       IN      NS      prab.K30.com.
@       IN      NS      tedd.K30.com.

prab    IN      A       192.226.1.2
tedd    IN      A       192.226.1.3

@       IN      A       192.226.3.2

alpha   IN      A       192.226.4.2
beta    IN      A       192.226.4.3
gamma   IN      A       192.226.4.4

delta   IN      A       192.226.5.2
epsilon IN      A       192.226.5.3

abbey	15   IN      A       192.226.2.23
penny   IN      A       192.226.3.2

obladi  IN      A       192.226.1.4
desmond IN      A       192.226.1.5
oblada  IN      A       192.226.1.6
molly   IN      A       192.226.1.7

vault   IN      A       192.226.1.4
vault   IN      A       192.226.1.5

core    IN      A       192.226.1.6
core    IN      A       192.226.1.7

www     IN      CNAME   penny.K30.com.
static  IN      CNAME   abbey.K30.com.
EOF
named-checkzone K30.com /etc/bind/K30/K30.com
service bind9 reload

echo "dig @192.226.1.2 K30.com SOA +short  di tedd"
echo "dig @192.226.1.3 K30.com SOA +short  di tedd"
echo "jalnkan dig @127.0.0.1 abbey.K30.com A di alpha"
echo "harusnya TTL nya udah abis"