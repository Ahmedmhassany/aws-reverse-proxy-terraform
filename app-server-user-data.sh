#!/bin/bash

dnf update -y
dnf install -y httpd

systemctl enable httpd
systemctl start httpd

cat > /var/www/html/index.html <<'EOF'
<html>
<head><title>Application Server</title></head>
<body>
<h1>Hello from Private Application Server</h1>
<p>Reverse Proxy Auto Scaling Lab</p>
</body>
</html>
EOF