#!/bin/bash

mkdir -p /var/www/orion

cat > /var/www/orion/index.html <<'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Orion</title>
</head>
<body>
    <h1>Orion - Abbey</h1>
    <p>Static content berhasil disajikan.</p>
</body>
</html>
EOF

cat > /etc/nginx/sites-available/abbey-proxy <<'EOF'
upstream core_backend {
    server 192.226.1.6;
    server 192.226.1.7;
}

server {
    listen 80 default_server;

    server_name abbey.K30.com;

    return 302 http://static.K30.com$request_uri;
}

server {
    listen 80;
    server_name static.K30.com;

    # Jalur khusus Orion - LOCAL STATIC
    location = /orion {
        return 301 /orion/;
    }

    location /orion/ {
        alias /var/www/orion/;
        index index.html;
    }

    # Request lainnya tetap ke Oblada/Molly
    location / {
        proxy_pass http://core_backend;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF