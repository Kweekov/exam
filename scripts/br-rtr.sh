#!/bin/bash
set -euo pipefail
# BR Router setup for ALT Linux Server 10
echo "[BR-RTR] Starting setup"
hostnamectl set-hostname br-rtr.au-team.irpo || true
sed -i 's/net.ipv4.ip_forward = 0/net.ipv4.ip_forward = 1/' /etc/sysctl.conf || true
mkdir -p /etc/net/ifaces/tun /etc/net/ifaces
echo "172.16.2.1/28" > /etc/net/ifaces/ens19/ipv4address || true
echo "default via 172.16.2.14" > /etc/net/ifaces/ens19/ipv4route || true
echo "nameserver 77.88.8.7" > /etc/resolv.conf || true
echo "192.168.1.30/27" > /etc/net/ifaces/ens20/ipv4address || true
echo "10.5.5.2/30" > /etc/net/ifaces/tun/ipv4address || true
cat > /etc/net/ifaces/tun/options <<'EOF'
TYPE=iptun
TUNTYPE=gre
TUNLOCAL=172.16.2.1
TUNREMOTE=172.16.1.1
TUNOPTIONS="ttl 64"
HOST=ens19
EOF
apt-get update -y
apt-get install -y sudo frr nftables
cat >> /etc/nftables/nftables.nft <<'EOF'
table inet nat {
  chain postrouting {
    type nat hook postrouting priority srcnat;
    oifname "ens19" masquerade
  }
}
EOF
if ! id -u net_admin >/dev/null 2>&1; then
  adduser --disabled-password --gecos "" net_admin || true
  usermod -aG wheel net_admin || true
  echo "net_admin ALL=(ALL:ALL) NOPASSWD: ALL" >> /etc/sudoers
  echo -e "P@ssw0rd\nP@ssw0rd" | passwd net_admin || true
fi
sed -i 's/ospfd=no/ospfd=yes/' /etc/frr/daemons || true
systemctl enable --now frr || true
systemctl enable --now nftables || true
timedatectl set-timezone Europe/Moscow || true
echo "[BR-RTR] Finished. Rebooting..."
reboot


