#!/bin/bash

set -e

echo "Updating packages..."
sudo apt update
sudo apt install -y curl zstd nvtop

echo "Installing Ollama..."
curl -fsSL https://ollama.com/install.sh | sh

echo "Configuring Ollama service..."

sudo mkdir -p /etc/systemd/system

sudo tee /etc/systemd/system/ollama.service >/dev/null <<'EOF'
[Unit]
Description=Ollama Service
After=network-online.target

[Service]
ExecStart=/usr/local/bin/ollama serve
User=ollama
Group=ollama
Restart=always
RestartSec=3

Environment="PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games:/usr/local/games:/snap/bin"
Environment="OLLAMA_HOST=0.0.0.0:11434"

[Install]
WantedBy=default.target
EOF

echo "Reloading systemd..."
sudo systemctl daemon-reload

echo "Enabling Ollama service..."
sudo systemctl enable ollama

echo "Restarting Ollama..."
sudo systemctl restart ollama

# echo "Waiting for Ollama to start..."
# sleep 5

echo "Checking service status..."
sudo systemctl status ollama --no-pager

echo "Pulling DeepSeek model..."
ollama pull deepseek-r1:70b

echo "Done!"
echo "API endpoint: http://<SERVER_IP>:11434"
