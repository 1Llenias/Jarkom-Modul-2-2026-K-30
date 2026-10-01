#!/bin/bash
apt update && apt install bind9 -y
cat > /etc/bind/named.conf.local << 'EOF'
zone "K30.com" {
    type forward;
    forward only;
    forwarders {
        192.226.1.2;
        192.226.1.3;
    };
};
EOF
cat > /etc/bind/named.conf.options << 'EOF'
options {
    directory "/var/cache/bind";
    recursion yes;
    allow-query { any; };
    dnssec-validation no;
};
EOF
named-checkconf
service named restart

# ini harusnya keluar 2.2 dengan TTL 25
rndc flush
dig @127.0.0.1 abbey.K30.com A 
echo "jalankan setup_dns_prab_v2"