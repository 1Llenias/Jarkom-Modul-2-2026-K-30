#!/bin/sh

hostname <nama-node>
echo <"nama-node"> > /etc/hostname

cat > /etc/resolv.conf <<EOF
nameserver 192.226.1.2
nameserver 192.226.1.3
nameserver 192.168.122.1
EOF