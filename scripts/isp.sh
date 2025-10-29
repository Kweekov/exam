#!/bin/bash
set -euo pipefail
# ISP setup for ALT Linux Server 10
echo "[ISP] Starting setup"
hostnamectl set-hostname isp || true
apt-get update -y
apt-get install -y nftables
# enable IP forwarding
sed -i 's/net.ipv4.ip_forward = 0/net.ipv4.ip_forward = 1/' /etc/sysctl.conf || true
# configure interfaces (ensure directory exists)
mkdir -p /etc/net/ifaces
echo "172.16.1.14/28" > /etc/net/ifaces/ens20/ipv4address || true
echo "172.16.2.14/28" > /etc/net/ifaces/ens21/ipv4address || true
# nftables NAT
cat >> /etc/nftables/nftables.nft <<'EOF'
table inet nat {
  chain postrouting {
    type nat hook postrouting priority srcnat;
    oifname "ens19" masquerade
  }
}
EOF
systemctl enable --now nftables || true
echo "[ISP] Finished. Rebooting..."
reboot