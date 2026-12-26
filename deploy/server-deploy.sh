#!/bin/bash
set -euxo pipefail
export HOME=/root
APP=/opt/app

# 1. Node.js mariyu npm install (modati sari matrame)
if ! command -v node >/dev/null; then
  apt-get -o DPkg::Lock::Timeout=300 update -y
  apt-get -o DPkg::Lock::Timeout=300 install -y nodejs npm
fi

# 2. PM2 install (Node app ni background lo run cheyyadaniki)
command -v pm2 >/dev/null || npm install -g pm2

# 3. App files ni correct place ki copy
mkdir -p $APP
rm -rf $APP/backend $APP/frontend
cp -r /tmp/app/backend /tmp/app/frontend $APP/

# 4. Backend dependencies install
cd $APP/backend
npm install --omit=dev

# 5. Backend ni PM2 tho start cheyyadam
pm2 delete enterprise-backend || true
pm2 start server.js --name enterprise-backend
pm2 save
pm2 startup systemd -u root --hp /root || true

# 6. Nginx config: frontend serve + /api backend ki proxy
cat > /etc/nginx/sites-available/default <<'EOF'
server {
    listen 80 default_server;
    root /opt/app/frontend;
    index index.html;

    location /api/ {
        proxy_pass http://127.0.0.1:5000;
        proxy_set_header Host $host;
    }
}
EOF
nginx -t && systemctl reload nginx
