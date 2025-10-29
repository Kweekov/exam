#!/bin/bash
set -euo pipefail
# HQ Server setup for ALT Linux Server 10
echo "[HQ-SRV] Starting setup"
hostnamectl set-hostname hq-srv.aks.aks || true
mkdir -p /etc/net/ifaces
echo "192.168.0.1/26" > /etc/net/ifaces/ens19/ipv4address || true
echo "default via 192.168.0.62" > /etc/net/ifaces/ens19/ipv4route || true
echo "nameserver 77.88.8.7" > /etc/resolv.conf || true
# create ssh user
if ! id -u sshuser >/dev/null 2>&1; then
  adduser --disabled-password --gecos "" sshuser || true
  usermod -aG wheel sshuser || true
  echo "sshuser ALL=(ALL:ALL) NOPASSWD: ALL" >> /etc/sudoers
  echo -e "P@ssw0rd\nP@ssw0rd" | passwd sshuser || true
fi
# configure sshd settings
grep -qxF "Port 2026" /etc/ssh/sshd_config || echo "Port 2026" >> /etc/ssh/sshd_config
grep -qxF "AllowUsers sshuser" /etc/ssh/sshd_config || echo "AllowUsers sshuser" >> /etc/ssh/sshd_config
grep -qxF "MaxAuthTries 2" /etc/ssh/sshd_config || echo "MaxAuthTries 2" >> /etc/ssh/sshd_config
grep -qxF "Banner /var/banner" /etc/ssh/sshd_config || echo "Banner /var/banner" >> /etc/ssh/sshd_config
echo "Authorized Access Only" > /var/banner || true
timedatectl set-timezone Europe/Moscow || true
apt-get update -y
apt-get install -y bind9
# configure bind zones (basic)
mkdir -p /etc/bind/zones
cat > /etc/bind/named.conf.local <<'EOF'
zone "au-team.irpo" {
  type master;
  file "/etc/bind/zones/au-team.irpo";
};
zone "168.192.in-addr.arpa" {
  type master;
  file "/etc/bind/zones/168.192.in-addr.arpa";
};
EOF
cat > /etc/bind/zones/au-team.irpo <<'EOF'
$TTL 604800
@ IN SOA hq-srv.au-team.irpo. root.au-team.irpo. (
  2 ; Serial
  604800 ; Refresh
  86400 ; Retry
  2419200 ; Expire
  604800 ) ; Negative Cache TTL
;
@ IN NS hq-srv.au-team.irpo.
hq-srv IN A 192.168.0.1
hq-rtr IN A 192.168.0.62
hq-cli IN A 192.168.0.65
br-rtr IN A 192.168.1.30
br-srv IN A 192.168.1.1
web.au-team.irpi IN A 172.16.2.14
docker.au-team.irpo IN A 172.16.1.14
EOF
cat > /etc/bind/zones/168.192.in-addr.arpa <<'EOF'
$TTL 604800
@ IN SOA hq-srv.au-team.irpo. root.au-team.irpo. (
  2 ; Serial
  604800 ; Refresh
  86400 ; Retry
  2419200 ; Expire
  604800 ) ; Negative Cache TTL
;
62 IN PTR hq-rtr.au-team.irpo.
65 IN PTR hq-cli.au-team.irpo.
EOF
systemctl enable --now bind9 || true
systemctl enable --now ssh || true
echo "[HQ-SRV] Finished. Rebooting..."
reboot


