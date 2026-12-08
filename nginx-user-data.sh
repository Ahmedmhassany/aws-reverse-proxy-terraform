#!/bin/bash
set -eux

dnf install -y nginx

cat > /etc/nginx/conf.d/reverse-proxy.conf <<'NGINX'
server {
    listen 80;
    server_name _;

    location / {
        proxy_pass http://internal-nternal-app-alb-453716265.eu-north-1.elb.amazonaws.com;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
NGINX

nginx -t
systemctl enable nginx
systemctl restart nginx
