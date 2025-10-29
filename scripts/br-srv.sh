#!/bin/bash
set -euo pipefail
# BR Server setup for ALT Linux Server 10
echo "[BR-SRV] Starting setup"
hostnamectl set-hostname br-srv.aks.aks || true
mkdir -p /etc/net/ifaces
echo "192.168.1.1/27" > /etc/net/ifaces/ens19/ipv4address || true
echo "default via 192.168.1.30" > /etc/net/ifaces/ens19/ipv4route || true
echo "nameserver 77.88.8.7" > /etc/resolv.conf || true
# create ssh user
if ! id -u sshuser >/dev/null 2>&1; then
  adduser --disabled-password --gecos "" sshuser || true
  usermod -aG wheel sshuser || true
  echo "sshuser ALL=(ALL:ALL) NOPASSWD: ALL" >> /etc/sudoers
  echo -e "P@ssw0rd\nP@ssw0rd" | passwd sshuser || true
fi
timedatectl set-timezone Europe/Moscow || true
systemctl enable --now ssh || true
echo "[BR-SRV] Finished. Rebooting..."
reboot


