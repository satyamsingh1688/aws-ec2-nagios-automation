# aws-ec2-nagios-automation
Automated setup of Nagios core and plugins on AWS EC2 Linux
Nagios Core Monitoring Setup on AWS EC2 (Amazon Linux)

End-to-end installation and configuration of Nagios Core (v4.0.8) and Nagios Plugins (v2.0.3) from source on an AWS EC2 Linux instance to monitor server health and system services.

Architecture & Workflow

• Cloud Infrastructure: AWS EC2 (Amazon Linux) with HTTP (Port 80) and SSH (Port 22) configured in Security Groups.
• Web Server: Apache (httpd) + PHP for serving the Nagios web UI.
• Monitoring Engine: Nagios Core compiled from source with custom user/group permissions (nagios & nagcmd).
• Metrics & Checks: Nagios Plugins for monitoring CPU load, disk usage, memory, SSH, and HTTP services.

Step-by-Step Installation Commands


1. Install Required Dependencies

bash
yum update -y
yum install -y httpd php gcc glibc glibc-common gd gd-devel make net-snmp openssl-devel wget unzip
Use code with caution.

2. Create Nagios User and Command Group

bash
useradd nagios
groupadd nagcmd
usermod -a -G nagcmd nagios
usermod -a -G nagcmd apache
Use code with caution.

3. Download, Compile & Install Nagios Core

Note: On newer GCC compilers, CC="gcc -fcommon" is required to avoid multiple definition errors during compilation of Nagios 4.0.8.
bash
mkdir -p ~/downloads && cd ~/downloads
wget prdownloads.sourceforge.net/sourceforge/nagios/nagios-4.0.8.tar.gz
tar zxvf nagios-4.0.8.tar.gz
cd nagios-4.0.8

./configure --with-command-group=nagcmd CC="gcc -fcommon"
make all
make install
make install-init
make install-config
make install-commandmode
make install-webconf
Use code with caution.

4. Configure Web Interface Authentication

bash
htpasswd -c /usr/local/nagios/etc/htpasswd.users nagiosadmin
Use code with caution.

5. Download & Install Nagios Plugins

bash
cd ~/downloads
wget nagios-plugins.org/download/nagios-plugins-2.0.3.tar.gz
tar zxvf nagios-plugins-2.0.3.tar.gz
cd nagios-plugins-2.0.3

./configure --with-nagios-user=nagios --with-nagios-group=nagcmd
make
make install
Use code with caution.

6. Verify Configuration & Start Services

bash
/usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg
systemctl enable --now httpd
systemctl enable --now nagios
Use code with caution.

Verification

1. Open <EC2-Public-IP>/nagios in a web browser.
2. Log in using username nagiosadmin and the password configured in Step 4.
3. Verify that Nagios Core status shows Running and check host/service metrics under Hosts and Services.
