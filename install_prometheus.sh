#!/bin/bash
set -e
set -euxo pipefail
echo ">>> install_prometheus.sh is running"

# === Skip if already installed ===
if [ -f /etc/systemd/system/prometheus.service ]; then
  echo "Prometheus already installed, skipping..."
  exit 0
fi

echo "=== Creating Prometheus user and directories ==="
sudo useradd --no-create-home --shell /sbin/nologin prometheus
sudo mkdir -p /etc/prometheus /var/lib/prometheus
sudo chown prometheus:prometheus /etc/prometheus /var/lib/prometheus

echo "=== Installing wget ==="
sudo dnf install -y wget

echo "=== Downloading Prometheus ==="
cd /tmp
wget https://github.com/prometheus/prometheus/releases/download/v2.48.1/prometheus-2.48.1.linux-amd64.tar.gz

echo "=== Extracting Prometheus ==="
tar xvf prometheus-2.48.1.linux-amd64.tar.gz

echo "=== Moving Prometheus to /opt/prometheus ==="
sudo mv prometheus-2.48.1.linux-amd64 /opt/prometheus

echo "=== Moving binaries to /usr/local/bin ==="
sudo mv /opt/prometheus/prometheus /usr/local/bin/
sudo mv /opt/prometheus/promtool /usr/local/bin/
sudo chown root:root /usr/local/bin/prometheus /usr/local/bin/promtool
sudo chmod 755 /usr/local/bin/prometheus /usr/local/bin/promtool

echo "=== Setting ownership for Prometheus directories ==="
sudo chown -R prometheus:prometheus /opt/prometheus
sudo chown -R prometheus:prometheus /etc/prometheus /var/lib/prometheus

echo "=== Creating Prometheus systemd service ==="
cat <<EOF | sudo tee /etc/systemd/system/prometheus.service > /dev/null
[Unit]
Description=Prometheus Monitoring
Wants=network-online.target
After=network-online.target

[Service]
User=prometheus
Group=prometheus
Type=simple
ExecStart=/usr/local/bin/prometheus \\
  --config.file=/opt/prometheus/prometheus.yml \\
  --storage.tsdb.path=/var/lib/prometheus \\
  --web.listen-address=0.0.0.0:9090

[Install]
WantedBy=multi-user.target
EOF

echo "=== Creating default prometheus.yml ==="
sudo tee /opt/prometheus/prometheus.yml > /dev/null <<EOF
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: "prometheus"
    static_configs:
      - targets: ["localhost:9090"]
EOF

echo "=== Setting ownership for prometheus.yml ==="
sudo chown prometheus:prometheus /opt/prometheus/prometheus.yml

echo "=== Disabling SELinux enforcement ==="
sudo setenforce 0

echo "=== Reloading systemd and starting Prometheus ==="
sudo systemctl daemon-reload
sudo systemctl enable prometheus
sudo systemctl start prometheus