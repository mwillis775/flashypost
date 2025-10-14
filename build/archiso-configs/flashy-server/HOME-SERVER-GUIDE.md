# Flashy Server Edition - Home Server Powerhouse

## 🏠 Perfect For:
- **Home NAS**: Samba, NFS, RAID support
- **Media Server**: Jellyfin with hardware transcoding
- **Self-Hosted Services**: Git, password manager, wiki, automation
- **Development Server**: Docker, Kubernetes, databases
- **Home Lab**: Virtualization, containers, networking
- **Security Gateway**: VPN, firewall, Pi-hole ad blocking
- **Monitoring Hub**: Grafana, Prometheus, Netdata
- **Backup Server**: Restic, Borg, Duplicity

---

## 📦 What's Included (250+ packages)

### 🗄️ File Sharing & NAS
```
✓ Samba - Windows file sharing
✓ NFS - Linux/Unix file sharing
✓ Avahi - Zero-config networking (Bonjour)
✓ WSDD - Windows Service Discovery
```

**Setup Time:** 5 minutes  
**Use Case:** Turn any mini PC into a network drive

---

### 🎬 Media Server
```
✓ Jellyfin - Netflix-style media server
✓ jellyfin-ffmpeg - Hardware transcoding
✓ Transmission - BitTorrent client
✓ yt-dlp - Download videos from anywhere
```

**Setup Time:** 10 minutes  
**Use Case:** Host your movie/music collection, access from anywhere

---

### 🔐 Security & Privacy
```
✓ Pi-hole - Network-wide ad blocking
✓ OpenVPN/WireGuard - VPN server
✓ Vaultwarden - Self-hosted password manager
✓ UFW - Firewall
✓ Fail2ban - Intrusion prevention
✓ ClamAV - Antivirus
✓ AppArmor - Mandatory access control
```

**Setup Time:** 20 minutes  
**Use Case:** Protect your entire home network

---

### 📊 Monitoring & Management
```
✓ Cockpit - Web-based server management
✓ Netdata - Real-time performance monitoring
✓ Grafana + Prometheus - Beautiful dashboards
✓ Telegraf - Metrics collection
✓ Munin/Nagios - Traditional monitoring
```

**Setup Time:** 15 minutes  
**Use Case:** See what's happening on your server from any device

---

### 🐳 Containers & Orchestration
```
✓ Docker + Docker Compose
✓ Podman (rootless containers)
✓ Kubernetes (k3s lightweight)
✓ Traefik - Reverse proxy with auto SSL
✓ HAProxy - Load balancer
```

**Setup Time:** 5 minutes  
**Use Case:** Run dozens of services in isolated containers

---

### 💾 Storage & RAID
```
✓ mdadm - Software RAID
✓ ZFS - Advanced filesystem
✓ SnapRAID - Flexible backup RAID
✓ MergerFS - Pool disks together
✓ SMART monitoring - Predict drive failures
```

**Setup Time:** 30 minutes  
**Use Case:** Protect data with redundancy, get warnings before drives fail

---

### 🏡 Home Automation
```
✓ Mosquitto - MQTT broker
✓ InfluxDB - Time-series database
✓ Node-RED (via Docker)
✓ Home Assistant (via Docker)
```

**Setup Time:** 20 minutes  
**Use Case:** Control smart home devices locally, no cloud needed

---

### 🌐 Self-Hosted Services
```
✓ Gitea - Your own GitHub
✓ DokuWiki - Documentation
✓ Vaultwarden - Bitwarden server
✓ Nextcloud (via Docker) - Your own Google Drive
✓ Plex/Jellyfin - Media streaming
```

**Setup Time:** Variable  
**Use Case:** Own your data, no subscriptions

---

### 🔧 Development & Databases
```
✓ PostgreSQL - SQL database
✓ Redis - In-memory cache
✓ InfluxDB - Time-series data
✓ MariaDB (easily added)
✓ MongoDB (via Docker)
```

**Setup Time:** 10 minutes  
**Use Case:** Host databases for development or production

---

### 📧 Email Server (Advanced)
```
✓ Postfix - SMTP server
✓ Dovecot - IMAP/POP3 server
✓ SpamAssassin - Spam filter
✓ OpenDKIM - Email authentication
```

**Setup Time:** 2-4 hours (complex)  
**Use Case:** Run your own email server (advanced users)

---

### 🖥️ Virtualization
```
✓ QEMU/KVM - Virtual machines
✓ libvirt - VM management
✓ virt-install - CLI VM creator
✓ Bridge networking
```

**Setup Time:** 20 minutes  
**Use Case:** Run other operating systems in VMs

---

### 🌍 Network Tools
```
✓ nmap - Network scanner
✓ Wireshark - Packet analyzer
✓ tcpdump - Network debugging
✓ iperf3 - Network speed testing
✓ Wake-on-LAN - Remote power on
```

**Setup Time:** Instant  
**Use Case:** Troubleshoot network issues, scan for devices

---

### 📦 Backup Solutions
```
✓ Restic - Modern backup tool
✓ Borg - Deduplicating backup
✓ Duplicity - Encrypted backups
✓ rsync - File synchronization
✓ Rclone - Cloud backup sync
```

**Setup Time:** 30 minutes  
**Use Case:** Automated backups to local drives or cloud

---

### 🎯 Automation
```
✓ Ansible - Server automation
✓ Terraform - Infrastructure as code
✓ Cron - Task scheduling
✓ Systemd timers - Modern scheduling
```

**Setup Time:** Variable  
**Use Case:** Automate server tasks and deployments

---

## 🚀 Quick Start Recipes

### Recipe 1: Basic Home NAS (30 minutes)
```bash
# 1. Install Flashy Server
# 2. Set up Samba share
sudo pacman -S samba
sudo systemctl enable smbd nmbd
# Edit /etc/samba/smb.conf
# Create shares and users

# 3. Enable network discovery
sudo systemctl enable avahi-daemon wsdd

# 4. Mount your drives
# 5. Share folders via Samba
```

**Result:** Network drive accessible from Windows, Mac, Linux

---

### Recipe 2: Media Server with Management (45 minutes)
```bash
# 1. Install Jellyfin
sudo systemctl enable jellyfin

# 2. Set up Cockpit for web management
sudo systemctl enable cockpit.socket
# Access at https://server-ip:9090

# 3. Add transmission for downloads
sudo systemctl enable transmission

# 4. Set up Pi-hole for ad blocking
# Follow Pi-hole installation
```

**Result:** Netflix-style media server + ad blocking + web management

---

### Recipe 3: Docker Host with Monitoring (20 minutes)
```bash
# 1. Enable Docker
sudo systemctl enable docker

# 2. Install Portainer (Docker management UI)
docker run -d -p 9000:9000 \
  --name portainer --restart always \
  -v /var/run/docker.sock:/var/run/docker.sock \
  portainer/portainer-ce

# 3. Enable Netdata monitoring
sudo systemctl enable netdata

# 4. Access Portainer at http://server-ip:9000
```

**Result:** Easy Docker container management with real-time monitoring

---

### Recipe 4: Complete Home Server Stack (2 hours)
```bash
# This sets up:
# - File sharing (Samba + NFS)
# - Media server (Jellyfin)
# - Ad blocking (Pi-hole)
# - VPN access (WireGuard)
# - Web management (Cockpit)
# - Monitoring (Netdata + Grafana)
# - Automated backups (Restic)

# Run the Flashy Server wizard:
sudo flashy-server-setup
```

**Result:** Full-featured home server replacing multiple cloud services

---

## 🎛️ Management Interfaces

### Web UIs Included:
| Service | Port | Purpose |
|---------|------|---------|
| Cockpit | 9090 | Server management |
| Jellyfin | 8096 | Media server |
| Transmission | 9091 | Download manager |
| Grafana | 3000 | Monitoring dashboards |
| Prometheus | 9090 | Metrics database |
| Netdata | 19999 | Real-time monitoring |
| Pi-hole | 80 | Ad blocking admin |

**Access:** `http://server-ip:port`

---

## 💪 Hardware Requirements

### Minimum (Basic NAS):
- **CPU:** 2 cores
- **RAM:** 2GB
- **Storage:** 1x boot drive + storage drives
- **Network:** Gigabit Ethernet

### Recommended (Media Server):
- **CPU:** 4 cores (Intel Quick Sync or AMD equivalent for transcoding)
- **RAM:** 4-8GB
- **Storage:** NVMe boot + HDD storage array
- **Network:** Gigabit Ethernet

### Ideal (Full Stack):
- **CPU:** 6+ cores (for VMs + containers)
- **RAM:** 16GB+
- **Storage:** NVMe boot + SSD cache + HDD RAID
- **Network:** 2.5GbE or 10GbE

---

## 🔧 Perfect Hardware Choices

### Entry Level ($200-400):
- Intel N100 mini PC (4 cores, 8GB RAM)
- Old laptop with broken screen
- Raspberry Pi 5 (8GB)

### Mid-Range ($400-800):
- Intel i5 mini PC (6 cores, 16GB RAM)
- Used Dell Optiplex SFF
- HP EliteDesk Mini

### High-End ($800-1500):
- AMD Ryzen 5900X mini PC
- Intel NUC Pro
- Custom mini-ITX build

---

## 📈 What Can You Replace?

| Cloud Service | Self-Hosted Alternative | Included? |
|---------------|-------------------------|-----------|
| Netflix | Jellyfin | ✅ |
| Spotify | Navidrome (Docker) | ⚙️ |
| Google Drive | Nextcloud (Docker) | ⚙️ |
| Dropbox | Syncthing | ⚙️ |
| LastPass | Vaultwarden | ✅ |
| GitHub | Gitea | ✅ |
| Gmail | Postfix + Dovecot | ✅ |
| Google Photos | Photoprism (Docker) | ⚙️ |
| Plex Pass | Jellyfin | ✅ |
| ExpressVPN | WireGuard/OpenVPN | ✅ |

✅ = Pre-installed  
⚙️ = Easy to add via Docker

**Annual Savings:** $500-1000+ in subscription fees

---

## 🛡️ Security Features

### Built-in Protection:
1. **Firewall:** UFW with sensible defaults
2. **Intrusion Detection:** Fail2ban blocks attackers
3. **Antivirus:** ClamAV scans files
4. **Security Auditing:** Lynis, RKHunter, AIDE
5. **AppArmor:** Mandatory access control
6. **Automatic Updates:** Unattended security patches
7. **SSH Hardening:** Key-only authentication
8. **VPN Ready:** WireGuard for secure remote access

---

## 📚 Learning Path

### Beginner (Week 1):
1. Set up basic Samba share
2. Enable Cockpit web management
3. Configure firewall rules
4. Set up automated backups

### Intermediate (Week 2-3):
1. Deploy Jellyfin media server
2. Set up Pi-hole ad blocking
3. Configure WireGuard VPN
4. Add monitoring with Netdata

### Advanced (Month 1+):
1. Deploy services with Docker
2. Set up Kubernetes cluster
3. Configure RAID storage
4. Build automated deployment pipeline

---

## 🎯 Common Use Cases

### Family Media Server:
- Store photos, videos, music
- Stream to any device
- Automatic photo backup from phones
- Share with family members

### Home Lab:
- Learn Docker/Kubernetes
- Test software deployments
- Practice DevOps skills
- Safe environment to break things

### Small Business Server:
- File sharing for team
- Backup workstations
- Host company wiki/docs
- Run business applications

### Privacy-Focused Setup:
- Replace all cloud services
- VPN for secure access
- Ad blocking network-wide
- Own your data completely

---

## 🔥 Pro Tips

### 1. Use Docker Compose
Most services are easier to manage with Docker:
```yaml
# docker-compose.yml
version: '3'
services:
  nextcloud:
    image: nextcloud
    ports:
      - 8080:80
    volumes:
      - ./data:/var/www/html
```

### 2. Automate Backups
```bash
# Restic to local drive + cloud
restic -r /backup/local backup /data
restic -r b2:bucket-name backup /data
```

### 3. Use Traefik for SSL
Automatic HTTPS for all services:
```yaml
traefik:
  image: traefik
  ports:
    - "80:80"
    - "443:443"
```

### 4. Monitor Everything
```bash
# Enable all monitoring
sudo systemctl enable netdata
sudo systemctl enable prometheus
sudo systemctl enable grafana
```

### 5. Document Your Setup
Use DokuWiki to document your configuration:
- IP addresses
- Port mappings
- Backup schedules
- Troubleshooting notes

---

## 🆘 Support Resources

### Included Documentation:
- `/usr/share/doc/flashy/server-setup-guide.md`
- `man flashy-server`
- Web UI help sections

### Community:
- Flashy Discord: [Link]
- Reddit: r/flashyos
- GitHub Discussions

### Quick Help:
```bash
flashy-server-help          # Interactive help
flashy-server-status        # System status
flashy-server-diagnose      # Troubleshooting
```

---

## 🎉 Why Flashy Server Edition?

### vs. TrueNAS:
- ✅ More flexible (not just NAS)
- ✅ Lighter weight
- ✅ Native Linux (not FreeBSD)
- ✅ Better container support

### vs. Ubuntu Server:
- ✅ Arch rolling release (latest packages)
- ✅ Pre-configured for home server
- ✅ Better documentation for common tasks
- ✅ Flashy personality 😏

### vs. Proxmox:
- ✅ Simpler for beginners
- ✅ Better for Docker-first workflow
- ✅ More modern tools
- ❌ Less mature virtualization (trade-off)

### vs. Unraid:
- ✅ Free and open source
- ✅ Native Linux performance
- ✅ More flexibility
- ❌ No fancy web UI (yet)

---

## 📊 Package Count

**Total Packages:** ~250 (vs. 122 in original)

**New Categories:**
- Home server essentials: 25+ packages
- Self-hosted services: 15+ packages
- Monitoring tools: 10+ packages
- Storage/RAID: 8+ packages
- Network utilities: 15+ packages
- Container orchestration: 8+ packages
- Security enhancements: 10+ packages
- Nice-to-have utilities: 15+ packages

**Size Impact:**
- ISO size: +500MB
- Installed size: +2GB
- Worth it: Absolutely! 🔥

---

**Flashy says:** *"Turn that old laptop into a home server that puts big tech to shame! Own your data, own your freedom!"* 💚🖥️

---

*For package list: `build/archiso-configs/flashy-server/packages.x86_64`*  
*For setup guide: Run `flashy-server-setup` after installation*
