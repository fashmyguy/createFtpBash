# Ubuntu vsftpd Installer

A small bash script that installs and configures a basic **vsftpd** FTP server
on Ubuntu, creates a dedicated FTP user, restricts them to their home
directory, and opens the firewall for passive-mode data ports.

## What it does

- Installs `vsftpd` via `apt`
- Backs up the original `/etc/vsftpd.conf`
- Writes a secure config: no anonymous login, local users allowed, uploads
  enabled, users chrooted to their home directory
- Creates a local user with `/usr/sbin/nologin` (FTP only, no SSH shell)
- Restarts and enables `vsftpd`
- Adds UFW rules for port `21` and passive range `40000–50000` (if UFW is
  active)

## Requirements

- Ubuntu (tested on 20.04/22.04/24.04)
- Root or `sudo`
- `ufw` (optional — only used if active)

## Usage

```bash
chmod +x install_ftp.sh
sudo ./install_ftp.sh
