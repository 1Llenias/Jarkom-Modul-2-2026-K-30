#!/bin/bash
echo "SOAL 18 HARUS DI-RESTORE."
echo "Pastikan Abbey kembali menjadi:"
echo "abbey IN A 192.226.2.2"

named-checkconf
named-checkzone K30.com "/etc/bind/K30/K30.com"
service bind9 restart

dig @192.226.1.2 abbey.K30.com A +short
dig @192.226.1.2 outbound.K30.com CNAME +short

update-rc.d bind9 defaults
