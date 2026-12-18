#!/bin/bash
set -eu

useradd -m -s /bin/bash appuser
echo 'appuser ALL=(ALL) NOPASSWD:ALL' >/etc/sudoers.d/appuser
chmod 440 /etc/sudoers.d/appuser

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y docker.io ufw
systemctl enable --now docker

ready=0
for i in 1 2 3 4 5 6 7 8 9 10; do
  if docker info >/dev/null 2>&1; then
    ready=1
    break
  fi
  sleep 1
done
if [ "$ready" -ne 1 ]; then
  echo "docker did not start" >&2
  exit 1
fi

mkdir -p /opt/intern-task-app/app
cat >/opt/intern-task-app/Dockerfile <<'EOF'
${dockerfile}
EOF
cat >/opt/intern-task-app/app/app.py <<'EOF'
${app_py}
EOF

docker build -t intern-task-app:local /opt/intern-task-app

cat >/etc/systemd/system/intern-task-app.service <<'EOF'
[Unit]
Description=intern-task-app
After=docker.service
Requires=docker.service

[Service]
Restart=always
ExecStartPre=/bin/sh -c 'for i in 1 2 3 4 5 6 7 8 9 10; do docker info >/dev/null 2>&1 && exit 0; sleep 1; done; exit 1'
ExecStart=/usr/bin/docker run --rm --name intern-task-app -p ${app_port}:${app_port} -e PORT=${app_port} intern-task-app:local
ExecStop=/usr/bin/docker stop intern-task-app

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now intern-task-app

ufw default deny incoming
ufw default allow outgoing
ufw allow ${app_port}/tcp
ufw --force enable
