#!/bin/bash
apt install php8.4-fpm -y

mkdir -p /var/www/eternal
service php8.4-fpm start
service php8.4-fpm status

cat > /var/www/eternal/index.php <<'EOF'
<?php
echo "<h1>Eternal - Penny</h1>";
echo "<p>PHP berhasil dirender.</p>";
echo "<p>PHP Version: " . PHP_VERSION . "</p>";
?>
EOF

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

    Alias /eternal /var/www/eternal

    <Directory /var/www/eternal>
        Options Indexes FollowSymLinks
        AllowOverride None
        Require all granted
        DirectoryIndex index.php index.html
    </Directory>

    <FilesMatch "\.php$">
        SetHandler "proxy:unix:/run/php/php8.4-fpm.sock|fcgi://localhost/"
    </FilesMatch>

    ProxyPass /eternal !

    <Proxy "balancer://vault">
        BalancerMember http://192.226.1.4
        BalancerMember http://192.226.1.5
        ProxySet lbmethod=byrequests
    </Proxy>

    ProxyPass / balancer://vault/
    ProxyPassReverse / balancer://vault/
</VirtualHost>
EOF

a2enmod proxy_fcgi
apache2ctl configtest
service apache2 restart


