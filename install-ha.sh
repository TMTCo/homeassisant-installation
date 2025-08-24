#!/bin/bash
# Home Assistant Supervised Installer Script for Debian 12 (Bookworm)
# Run this as root or with sudo privileges

set -e

echo "=== Updating system ==="
apt update && apt upgrade -y

echo "=== Installing required dependencies ==="
apt install -y \
    jq wget curl udisks2 libglib2.0-bin network-manager \
    dbus software-properties-common apparmor-utils \
    apt-transport-https ca-certificates \
    systemd-journal-remote \
    avahi-daemon \
    apparmor \
    docker.io

echo "=== Enabling and starting Docker ==="
systemctl enable docker
systemctl start docker

echo "=== Downloading OS Agent ==="
OS_AGENT_VERSION=$(curl -s https://api.github.com/repos/home-assistant/os-agent/releases/latest | jq -r '.tag_name')
ARCH=$(dpkg --print-architecture)
wget https://github.com/home-assistant/os-agent/releases/download/${OS_AGENT_VERSION}/os-agent_${OS_AGENT_VERSION}_linux_${ARCH}.deb -O os-agent.deb

echo "=== Installing OS Agent ==="
dpkg -i os-agent.deb || apt --fix-broken install -y

echo "=== Downloading Home Assistant Supervised installer ==="
wget https://github.com/home-assistant/supervised-installer/releases/latest/download/homeassistant-supervised.deb -O homeassistant-supervised.deb

echo "=== Installing Home Assistant Supervised ==="
dpkg -i homeassistant-supervised.deb || apt --fix-broken install -y

echo "=== Installation Complete! ==="
echo "Access Home Assistant at: http://$(hostname -I | awk '{print $1}'):8123"
