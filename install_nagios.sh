#!/bin/bash

Automated Nagios Core (v4.0.8) & Plugins (v2.0.3) Installation Script


OS: Amazon Linux (EC2)


Usage: sudo bash install_nagios.sh

set -e
NAGIOS_PASS="Nagios@123"
echo "=== 1. Updating System & Installing Dependencies ==="
yum update -y
yum install -y httpd php gcc glibc glibc-common gd gd-devel make net-snmp openssl-devel wget unzip
echo "=== 2. Creating Nagios User & Group ==="
id -u nagios &>/dev/null || useradd nagios
getent group nagcmd &>/dev/null || groupadd nagcmd
usermod -a -G nagcmd nagios
usermod -a -G nagcmd apache
echo "=== 3. Downloading & Compiling Nagios Core ==="
mkdir -p /root/downloads && cd /root/downloads
wget -q prdownloads.sourceforge.net/sourceforge/nagios/nagios-4.0.8.tar.gz
tar -zxf nagios-4.0.8.tar.gz
cd nagios-4.0.8
./configure --with-command-group=nagcmd CC="gcc -fcommon"
make all
make install
make install-init
make install-config
make install-commandmode
make install-webconf
echo "=== 4. Setting Web UI Password (nagiosadmin) ==="
htpasswd -bc /usr/local/nagios/etc/htpasswd.users nagiosadmin "$NAGIOS_PASS"
echo "=== 5. Downloading & Installing Nagios Plugins ==="
cd /root/downloads
wget -q nagios-plugins.org/download/nagios-plugins-2.0.3.tar.gz
tar -zxf nagios-plugins-2.0.3.tar.gz
cd nagios-plugins-2.0.3
./configure --with-nagios-user=nagios --with-nagios-group=nagcmd
make
make install
echo "=== 6. Verifying Configuration & Starting Services ==="
/usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg
systemctl enable --now httpd
systemctl enable --now nagios
echo "===================================================="
echo "Nagios Setup Complete!"
echo "URL: http://$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4)/nagios"
echo "Username: nagiosadmin"
echo "Password: $NAGIOS_PASS"
echo "===================================================="
