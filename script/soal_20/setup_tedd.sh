#!/bin/bash

named-checkconf
service bind9 restart
update-rc.d bind9 defaults

dig @192.226.1.2 K30.com SOA +short
dig @192.226.1.3 K30.com SOA +short
dig @192.226.1.3 abbey.K30.com A +short