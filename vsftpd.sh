#!/usr/bin/env bash
set -euo pipefail

# --- Install vsftpd ---
apt update
apt install -y vsftpd

# --- Backup original config ---
cp /etc/vsftpd.conf /etc/vsftpd.conf.bak

# --- Write config allowing root FTP login, chrooted to /root ---
tee /etc/vsftpd.conf > /dev/null <<'EOF'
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

# Allow root to log in over FTP
userlist_enable=YES
userlist_deny=NO
userlist_file=/etc/vsftpd.userlist
EOF

# --- Explicitly allow root ---
echo "root" > /etc/vsftpd.userlist

# --- Ensure PAM allows root login ---
if [ -f /etc/pam.d/vsftpd ]; then
    sed -i 's/^#\?auth\s*required\s*pam_listfile.*$/auth required pam_listfile.so item=user sense=deny file=\/etc\/ftpusers onerr=succeed/' /etc/pam.d/vsftpd
fi
# Remove root from the deny list if present
if [ -f /etc/ftpusers ]; then
    sed -i '/^root$/d' /etc/ftpusers
fi

# --- Ensure /root is accessible and writable ---
chmod 755 /root

# --- Restart and enable ---
systemctl restart vsftpd
systemctl enable vsftpd

# --- Firewall ---
if command -v ufw &>/dev/null && ufw status | grep -q "Status: active"; then
    ufw allow 21/tcp
    ufw allow 40000:50000/tcp
    ufw reload
    echo "[+] UFW rules added."
fi

echo "[+] FTP server ready for root."
echo "    User: root"
echo "    Password: your root password"
echo "    Port: 21 (control), 40000-50000 (passive)"
