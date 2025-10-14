# Flashy Server - Quick Reference Card

## 🚀 30-Second Setups

### 1. File Server (Samba)
```bash
# Install & enable
sudo systemctl enable smbd nmbd avahi-daemon

# Create share directory
sudo mkdir -p /srv/shares/public
sudo chmod 777 /srv/shares/public

# Quick config
echo '[Public]
path = /srv/shares/public
writable = yes
guest ok = yes' | sudo tee -a /etc/samba/smb.conf

# Start services
sudo systemctl start smbd nmbd avahi-daemon
```
**Access:** `\\server-ip\Public` (Windows) or `smb://server-ip/Public` (Mac/Linux)

---

### 2. Media Server (Jellyfin)
```bash
# Enable & start
sudo systemctl enable --now jellyfin

# Open firewall
sudo ufw allow 8096/tcp
```
**Access:** `http://server-ip:8096`

---

### 3. Web Management (Cockpit)
```bash
# Enable & start
sudo systemctl enable --now cockpit.socket

# Open firewall
sudo ufw allow 9090/tcp
```
**Access:** `https://server-ip:9090`

---

### 4. Real-time Monitoring (Netdata)
```bash
# Enable & start
sudo systemctl enable --now netdata

# Open firewall
sudo ufw allow 19999/tcp
```
**Access:** `http://server-ip:19999`

---

### 5. Docker Management (Portainer)
```bash
# Deploy Portainer
docker run -d \
  --name portainer \
  --restart always \
  -p 9000:9000 \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v portainer_data:/data \
  portainer/portainer-ce

# Open firewall
sudo ufw allow 9000/tcp
```
**Access:** `http://server-ip:9000`

---

### 6. Ad Blocking (Pi-hole)
```bash
# Install via curl
curl -sSL https://install.pi-hole.net | bash

# Or via Docker
docker run -d \
  --name pihole \
  -p 53:53/tcp -p 53:53/udp \
  -p 80:80 \
  -e TZ=America/New_York \
  -v pihole_config:/etc/pihole \
  -v pihole_dnsmasq:/etc/dnsmasq.d \
  pihole/pihole:latest
```
**Access:** `http://server-ip/admin`

---

### 7. VPN Server (WireGuard)
```bash
# Install wireguard-tools (already included)

# Generate keys
wg genkey | tee privatekey | wg pubkey > publickey

# Configure /etc/wireguard/wg0.conf
sudo wg-quick up wg0
sudo systemctl enable wg-quick@wg0
```

---

### 8. Backup to External Drive
```bash
# Using rsync
sudo rsync -av --delete /data/ /mnt/backup/

# Or using Restic
restic init -r /mnt/backup
restic backup -r /mnt/backup /data
```

---

## 📊 Web Interfaces Quick List

| Service | Port | URL | Purpose |
|---------|------|-----|---------|
| Cockpit | 9090 | https://IP:9090 | Server management |
| Jellyfin | 8096 | http://IP:8096 | Media server |
| Portainer | 9000 | http://IP:9000 | Docker GUI |
| Netdata | 19999 | http://IP:19999 | Monitoring |
| Grafana | 3000 | http://IP:3000 | Dashboards |
| Prometheus | 9090 | http://IP:9090 | Metrics |
| Pi-hole | 80 | http://IP/admin | Ad blocking |
| Transmission | 9091 | http://IP:9091 | Downloads |

---

## 🔥 One-Liner Installs

### Nextcloud (Docker)
```bash
docker run -d -p 8080:80 --name nextcloud -v nextcloud:/var/www/html nextcloud
```

### Home Assistant (Docker)
```bash
docker run -d --name homeassistant --privileged --net=host -v /path/to/config:/config homeassistant/home-assistant:stable
```

### Gitea (Docker)
```bash
docker run -d --name gitea -p 3000:3000 -p 222:22 -v gitea:/data gitea/gitea:latest
```

### Vaultwarden (Docker)
```bash
docker run -d --name vaultwarden -p 8000:80 -v vaultwarden:/data vaultwarden/server:latest
```

---

## 🛡️ Security Quick Commands

### Firewall Setup
```bash
# Enable firewall
sudo ufw enable

# Allow SSH
sudo ufw allow 22/tcp

# Allow specific services
sudo ufw allow 80,443,8096,9090/tcp

# Check status
sudo ufw status
```

### Check for Intrusions
```bash
# Fail2ban status
sudo fail2ban-client status

# Check banned IPs
sudo fail2ban-client status sshd

# View auth logs
sudo journalctl -u sshd -f
```

### Security Scan
```bash
# Run Lynis audit
sudo lynis audit system

# Check for rootkits
sudo rkhunter --check

# Scan for malware
sudo clamscan -r /home
```

---

## 💾 Storage Commands

### Check Disk Space
```bash
# Simple
df -h

# Better view
ncdu /

# SMART status
sudo smartctl -a /dev/sda
```

### Create RAID Array
```bash
# RAID 1 (mirror)
sudo mdadm --create /dev/md0 --level=1 --raid-devices=2 /dev/sdb /dev/sdc

# Monitor build
watch cat /proc/mdstat
```

### ZFS Pool
```bash
# Create pool
sudo zpool create mypool /dev/sdb /dev/sdc

# Check status
sudo zpool status

# Create dataset
sudo zfs create mypool/data
```

---

## 📈 Monitoring Commands

### System Status
```bash
# CPU/RAM/Disk
htop

# Better alternative
btop

# Network
iftop

# Disk I/O
iotop

# All-in-one
sudo netdata
```

### Container Stats
```bash
# Docker
docker stats

# Podman
podman stats

# Via Cockpit
# Open https://server-ip:9090
```

---

## 🔄 Backup Commands

### Restic (Modern)
```bash
# Initialize repo
restic init -r /backup/location

# Backup
restic backup -r /backup/location /data

# Restore
restic restore -r /backup/location latest --target /restore

# List snapshots
restic snapshots -r /backup/location
```

### Borg (Deduplication)
```bash
# Initialize
borg init --encryption=repokey /backup/location

# Backup
borg create /backup/location::backup-name /data

# Restore
borg extract /backup/location::backup-name
```

### Rsync (Simple)
```bash
# Local backup
rsync -av --delete /data/ /backup/

# Remote backup
rsync -av -e ssh /data/ user@remote:/backup/
```

---

## 🌐 Network Commands

### Network Scan
```bash
# Find devices
nmap -sn 192.168.1.0/24

# Port scan
nmap -p- 192.168.1.100

# Service detection
nmap -sV 192.168.1.100
```

### Speed Test
```bash
# Internet speed
speedtest-cli

# Local network
iperf3 -s  # On server
iperf3 -c server-ip  # On client
```

### Wake on LAN
```bash
# Wake computer
wakeonlan AA:BB:CC:DD:EE:FF
```

---

## 🐳 Docker Quick Commands

### Management
```bash
# List containers
docker ps -a

# View logs
docker logs -f container-name

# Execute command
docker exec -it container-name bash

# Restart
docker restart container-name

# Update container
docker pull image:latest
docker-compose up -d
```

### Cleanup
```bash
# Remove stopped containers
docker container prune

# Remove unused images
docker image prune -a

# Remove unused volumes
docker volume prune

# Full cleanup
docker system prune -a
```

---

## 🔧 Maintenance Commands

### System Updates
```bash
# Update packages
sudo pacman -Syu

# Update containers
docker-compose pull && docker-compose up -d
```

### Log Management
```bash
# View logs
sudo journalctl -xe

# Follow logs
sudo journalctl -f

# Clear old logs
sudo journalctl --vacuum-time=7d
```

### Service Management
```bash
# Status
sudo systemctl status service-name

# Start/Stop
sudo systemctl start service-name
sudo systemctl stop service-name

# Enable/Disable
sudo systemctl enable service-name
sudo systemctl disable service-name
```

---

## 📱 Remote Access

### SSH
```bash
# Connect
ssh user@server-ip

# With key
ssh -i ~/.ssh/id_rsa user@server-ip

# Copy files
scp file.txt user@server-ip:/path/
```

### VPN (WireGuard)
```bash
# Server side
sudo wg-quick up wg0

# Client side
sudo wg-quick up wg0

# Check status
sudo wg show
```

---

## 🆘 Troubleshooting

### Service not starting?
```bash
# Check logs
sudo journalctl -u service-name -xe

# Check config
sudo service-name -t  # For nginx/apache

# Check ports
sudo netstat -tulpn | grep port
```

### Disk full?
```bash
# Find large files
sudo du -h / | sort -rh | head -20

# Clean package cache
sudo pacman -Sc

# Clean Docker
docker system prune -a
```

### Network issues?
```bash
# Check interface
ip addr show

# Check routing
ip route show

# Test DNS
nslookup google.com

# Restart networking
sudo systemctl restart NetworkManager
```

---

## 📚 Useful Aliases

Add to `~/.bashrc`:
```bash
alias dps='docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'
alias dlog='docker logs -f'
alias dexec='docker exec -it'
alias update='sudo pacman -Syu'
alias ports='sudo netstat -tulpn'
alias myip='curl ifconfig.me'
```

---

## 🎯 Common Recipes

### Recipe: Basic NAS
```bash
systemctl enable smbd nmbd avahi-daemon
mkdir -p /srv/shares/public
echo '[Public]
path = /srv/shares/public
writable = yes' | sudo tee -a /etc/samba/smb.conf
systemctl start smbd nmbd avahi-daemon
```

### Recipe: Media Server Stack
```bash
systemctl enable jellyfin transmission
ufw allow 8096,9091/tcp
systemctl start jellyfin transmission
```

### Recipe: Monitoring Stack
```bash
systemctl enable netdata prometheus grafana
ufw allow 19999,9090,3000/tcp
systemctl start netdata prometheus grafana
```

---

**Flashy says:** *"Keep this card handy - you'll be a server pro in no time!"* 💚

---

*For detailed guides, see: HOME-SERVER-GUIDE.md*
