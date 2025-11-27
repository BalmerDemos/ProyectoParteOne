#!/bin/bash
set -e

# Update system
sudo dnf update -y

# Install required dependencies
sudo dnf install -y fontconfig freetype urw-fonts

# Download and install Grafana OSS RPM
GRAFANA_RPM="grafana-10.2.3-1.x86_64.rpm"
GRAFANA_URL="https://dl.grafana.com/oss/release/$GRAFANA_RPM"

# Download RPM if not already present
if [ ! -f "/tmp/$GRAFANA_RPM" ]; then
    curl -L "$GRAFANA_URL" -o "/tmp/$GRAFANA_RPM"
fi

# Install Grafana
sudo dnf install -y "/tmp/$GRAFANA_RPM"

# Enable and start Grafana service
sudo systemctl enable grafana-server
sudo systemctl start grafana-server

# Check status
sudo systemctl status grafana-server