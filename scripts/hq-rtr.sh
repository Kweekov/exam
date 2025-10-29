#!/bin/bash
set -euo pipefail
# HQ Router setup for ALT Linux Server 10
echo "[HQ-RTR] Starting setup"
hostnamectl set-hostname hq-rtr.au-team.irpo || true
sed -i 's/net.ipv4.ip_forward = 0/net.ipv4.ip_forward = 1/' /etc/sysctl.conf || true
mkdir -p /etc/net/ifaces/tun /etc/net/ifaces
echo "172.16.1.1/28" > /etc/net/ifaces/ens19/ipv4address || true
echo "default via 172.16.1.14" > /etc/net/ifaces/ens19/ipv4route || true
echo "nameserver 77.88.8.7" > /etc/resolv.conf || true
echo "10.5.5.1/30" > /etc/net/ifaces/tun/ipv4address || true
cat > /etc/net/ifaces/tun/options <<'EOF'
TYPE=iptun
TUNTYPE=gre
TUNLOCAL=172.16.1.1
TUNREMOTE=172.16.2.1
TUNOPTIONS="ttl 64"
HOST=ens19
EOF
# Install packages
apt-get update -y
apt-get install -y sudo frr nftables NetworkManager-tui NetworkManager-ovs isc-dhcp-server openvswitch-switch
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
systemctl enable --now NetworkManager || true
systemctl enable --now openvswitch-switch || true
# create bridge and VLANs (openvswitch commands)
ovs-vsctl add-br hq-sw || true
ovs-vsctl add-port hq-sw ens20 tag=100 || true
ovs-vsctl add-port hq-sw ens21 tag=200 || true
ovs-vsctl add-port hq-sw ens22 tag=999 || true
ovs-vsctl add-port hq-sw vlan100 tag=100 -- set interface vlan100 type=internal || true
ovs-vsctl add-port hq-sw vlan200 tag=200 -- set interface vlan200 type=internal || true
ovs-vsctl add-port hq-sw vlan999 tag=999 -- set interface vlan999 type=internal || true
systemctl restart openvswitch-switch || true
systemctl restart NetworkManager || true
ip link set hq-sw up || true
# create vlan assign script
cat > /root/vlan.sh <<'EOF'
ip a add 192.168.0.62/26 dev vlan100 || true
ip a add 192.168.0.78/28 dev vlan200 || true
ip a add 192.168.0.88/29 dev vlan999 || true
systemctl restart isc-dhcp-server || true
EOF
chmod +x /root/vlan.sh || true
# ensure vlan.sh runs on login
grep -qxF "bash /root/vlan.sh" /root/.bashrc || echo "bash /root/vlan.sh" >> /root/.bashrc
# create admin user
if ! id -u net_admin >/dev/null 2>&1; then
  adduser --disabled-password --gecos "" net_admin || true
  usermod -aG wheel net_admin || true
  echo "net_admin ALL=(ALL:ALL) NOPASSWD: ALL" >> /etc/sudoers
  echo -e "P@ssw0rd\nP@ssw0rd" | passwd net_admin || true
fi
# configure DHCP for vlan200 (appends if not present)
DHCP_CONF="/etc/dhcp/dhcpd.conf"
mkdir -p /etc/dhcp
if ! grep -q "subnet 192.168.0.64 netmask 255.255.255.240" $DHCP_CONF 2>/dev/null; then
  cat >> $DHCP_CONF <<'EOF'
subnet 192.168.0.64 netmask 255.255.255.240 {
  range 192.168.0.65 192.168.0.77;
  option routers 192.168.0.78;
  option domain-name-servers 192.168.0.1;
  option domain-name "au-team.irpo";
  default-lease-time 6000;
  max-lease-time 7200;
}
EOF
fi
# enable ospfd in FRR
sed -i 's/ospfd=no/ospfd=yes/' /etc/frr/daemons || true
systemctl enable --now isc-dhcp-server || true
systemctl enable --now frr || true
timedatectl set-timezone Europe/Moscow || true
echo "[HQ-RTR] Finished. Rebooting..."
reboot


