#!/bin/bash
set -euo pipefail
# HQ CLI (workstation) setup for ALT Linux Workstation 10
echo "[HQ-CLI] Starting setup"
hostnamectl set-hostname hq-cli.aks.aks || true
timedatectl set-timezone Europe/Moscow || true
mkdir -p /etc/net/ifaces
echo "192.168.0.65/28" > /etc/net/ifaces/ens19/ipv4address || true
echo "default via 192.168.0.78" > /etc/net/ifaces/ens19/ipv4route || true
echo "nameserver 77.88.8.7" > /etc/resolv.conf || true
echo "[HQ-CLI] Finished. Rebooting..."
reboot


