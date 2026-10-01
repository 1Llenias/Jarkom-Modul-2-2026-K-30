#!/bin/bash
cp /etc/apache2/sites-available/penny-proxy.conf /etc/apache2/sites-available/penny-proxy.conf.backup
cat > /etc/apache2/sites-available/penny-proxy.conf <<'EOF'
<VirtualHost *:80>
    ServerName penny.K30.com
    ServerAlias 192.226.3.2

    Redirect permanent / http://www.K30.com/
</VirtualHost>

<VirtualHost *:80>
    ServerName www.K30.com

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

apache2ctl configtest
service apache2 restart

curl -i http://192.226.3.2
curl -i http://penny.K30.com
curl -i http://www.K30.com