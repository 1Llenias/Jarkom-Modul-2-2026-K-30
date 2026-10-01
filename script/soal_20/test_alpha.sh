#!/bin/bash

echo "###DNS TEST###"

dig @127.0.0.1 www.K30.com +short
dig @127.0.0.1 static.K30.com +short
dig @127.0.0.1 outbound.K30.com

echo
echo "### TXT RECORDS ###"

dig @127.0.0.1 alpha.K30.com TXT +short
dig @127.0.0.1 beta.K30.com TXT +short
dig @127.0.0.1 gamma.K30.com TXT +short
dig @127.0.0.1 delta.K30.com TXT +short
dig @127.0.0.1 epsilon.K30.com TXT +short

echo "###WEB TEST###"

echo "--- www.K30.com ---"
curl -I http://www.K30.com/

echo "--- static.K30.com ---"
curl -I http://static.K30.com/

echo "--- Eternal ---"
curl http://www.K30.com/eternal/

echo "--- Orion ---"
curl http://static.K30.com/orion/

echo "--- Outbound ---"
curl -H 'Host: http.badssl.com' http://outbound.K30.com/

echo "###FINAL ABBEY IP###"

dig @127.0.0.1 abbey.K30.com A +short