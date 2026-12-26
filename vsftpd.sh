#!/usr/bin/env bash
set -euo pipefail

# --- Configuration ---
FTP_USER="ftpuser"
FTP_PASS="ChangeMe123!"   # Change this before running
FTP_DIR="/home/$FTP_USER"

# --- Install vsftpd ---
sudo apt update
sudo apt install -y vsftpd

# --- Backup original config ---
sudo cp /etc/vsftpd.conf /etc/vsftpd.conf.bak

# --- Write a secure basic configuration ---
sudo tee /etc/vsftpd.conf > /dev/null <<EOF
listen=YES
listen_ipv6=NO
anonymous_enable=NO
local_enable=YES
write_enable=YES
local_umask=022
chroot_local_user=YES
allow_writeable_chroot=YES
use_localtime=YES
xferlog_enable=YES
pasv_enable=YES
pasv_min_port=40000
pasv_max_port=50000
EOF

# --- Create FTP user (no SSH shell) ---
if ! id "$FTP_USER" &>/dev/null; then
    sudo useradd -m -d "$FTP_DIR" -s /usr/sbin/nologin "$FTP_USER"
    echo "$FTP_USER:$FTP_PASS" | sudo chpasswd
fi

# --- Ensure home directory permissions ---
sudo chown -R "$FTP_USER:$FTP_USER" "$FTP_DIR"
sudo chmod 755 "$FTP_DIR"

# --- Restart and enable vsftpd ---
sudo systemctl restart vsftpd
sudo systemctl enable vsftpd

# --- Firewall (UFW) ---
if command -v ufw &>/dev/null && sudo ufw status | grep -q "Status: active"; then
    sudo ufw allow 21/tcp
    sudo ufw allow 40000:50000/tcp
    sudo ufw reload
    echo "[+] UFW rules added for FTP control and passive ports."
fi

echo "[+] FTP server installed."
echo "    User: $FTP_USER"
echo "    Pass: $FTP_PASS"
echo "    Port: 21 (control), 40000-50000 (passive data)"
