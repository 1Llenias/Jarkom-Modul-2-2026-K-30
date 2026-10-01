#!/bin/bash
a2enmod remoteip
cat > /etc/apache2/conf-available/remoteip.conf <<'EOF'
RemoteIPHeader X-Real-IP
RemoteIPTrustedProxy 192.226.3.2
EOF
a2enconf remoteip

apache2ctl configtest
service apache2 restart

