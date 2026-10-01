#!/bin/bash
cp /etc/nginx/sites-available/abbey-proxy /etc/nginx/sites-available/abbey-proxy.backup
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

    location / {
        proxy_pass http://core_backend;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

nginx -t
service nginx restart