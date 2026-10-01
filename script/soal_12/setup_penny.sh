#!/bin/bash
# setup creds
apt install apache2-utils
htpasswd -c /etc/apache2/.htpasswd prabs
# masukin pakar_pinter_jadi_gob*** 
cat /etc/apache2/.htpasswd

cat > /etc/apache2/sites-available/penny-proxy.conf <<'EOF'
<VirtualHost *:80>

    ServerName penny.K30.com

    ProxyPreserveHost On
    ProxyRequests Off

    <Proxy "balancer://vault">
        BalancerMember http://192.226.1.4
        BalancerMember http://192.226.1.5

        ProxySet lbmethod=byrequests
    </Proxy>

    <Location "/admin">
        AuthType Basic
        AuthName "Restricted Area"
        AuthUserFile /etc/apache2/.htpasswd
        Require user prabs
    </Location>

    ProxyPass / balancer://vault/
    ProxyPassReverse / balancer://vault/

    RequestHeader set X-Real-IP expr=%{REMOTE_ADDR}

</VirtualHost>
EOF
service apache2 restart