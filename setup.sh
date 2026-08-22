#!/bin/bash
set -e

# Install Docker
apt-get update
apt-get install -y docker.io git nginx

# Add ubuntu user to docker group (for manual use later if needed)
usermod -aG docker ubuntu

# Clone the app
git clone https://github.com/cyber-mya/taskapi.git /home/ubuntu/taskapi
cd /home/ubuntu/taskapi

# Build and run the container
docker build -t taskapi:1.0 .
docker run -d -p 8000:8000 --name taskapi --restart unless-stopped taskapi:1.0

# Configure nginx
cat > /etc/nginx/sites-available/taskapi << 'EOF'
server {
    listen 80;
    server_name _;

    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

ln -sf /etc/nginx/sites-available/taskapi /etc/nginx/sites-enabled/taskapi
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl reload nginx
