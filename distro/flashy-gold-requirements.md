# Flashy OS Gold Edition - Requirements & Features

## Unique Feature: Dual-Boot Server Installation

### Concept:
Flashy Gold will install TWO operating systems on the same drive:
1. **Flashy Gold** - Full-featured desktop environment
2. **Flashy Server** - Minimal headless server distro

### User Experience:

During Flashy Gold installation, users will see:

```
┌─────────────────────────────────────────────────┐
│  Flashy Gold Installation - Server Option       │
├─────────────────────────────────────────────────┤
│                                                  │
│  Would you like to install Flashy Server        │
│  alongside Flashy Gold?                          │
│                                                  │
│  ○ Yes, install both (Recommended)              │
│    • Share user settings between both           │
│    • Easy containerized server hosting          │
│    • Boot menu to choose desktop or server      │
│                                                  │
│  ○ Custom server configuration                  │
│    • Different username/password for server     │
│    • Separate user accounts                     │
│                                                  │
│  ○ No, desktop only                             │
│    • Install Flashy Gold only                   │
│                                                  │
└─────────────────────────────────────────────────┘
```

### Configuration Options:

#### Option 1: Shared Settings (Default)
- **Same username** on both Gold and Server
- **Same password** on both systems
- **Shared home directory** (optional)
- **SSH keys synced** between both
- **Docker/Podman configs shared**

#### Option 2: Separate Settings
- **Different username** for server
- **Different password** for server
- **Isolated environments**
- Security-focused separation

#### Option 3: Flashy Defaults
- Gold: `flashy` / `flashy`
- Server: `flashy-server` / `flashy-server`
- Pre-configured for easy testing

### Technical Implementation:

#### Disk Partitioning:
```
/dev/sda1  - EFI System (512MB)
/dev/sda2  - Flashy Gold Root (50GB)
/dev/sda3  - Flashy Server Root (20GB)
/dev/sda4  - Shared Home (remaining space)
```

#### Boot Menu (GRUB):
```
Flashy OS Boot Menu
─────────────────────
→ Flashy Gold (Desktop)
  Flashy Server (Headless)
  Advanced Options
  System Recovery
```

#### Use Cases:

1. **Development Workflow**
   - Desktop for coding/browsing
   - Server for testing deployments
   - No need for separate VM

2. **Content Creator + Server**
   - Gold for video editing, design work
   - Server for hosting portfolio, services
   - One machine, two purposes

3. **Learning Environment**
   - Desktop for tutorials and learning
   - Server for practicing sysadmin skills
   - Easy switching between environments

4. **Portable Infrastructure**
   - Boot Gold for normal use
   - Boot Server for hosting events
   - USB stick with full server capability

### Server Features:

When booting into Flashy Server:
- **No GUI** - Command line only
- **Docker pre-installed** - Ready for containers
- **Kubernetes tools** - For orchestration
- **Web server stack** - Nginx, PostgreSQL ready
- **Monitoring tools** - Prometheus, Grafana
- **SSH enabled** by default
- **Firewall configured** automatically
- **Auto-updates** optional

### Installation Process:

```bash
# 1. Boot Flashy Gold ISO
# 2. Run installer (Calamares or flashy-installer)
# 3. Choose server option
# 4. Configure settings:
    - Hostname for Gold: flashy-desktop
    - Hostname for Server: flashy-server
    - Username: <user choice>
    - Password: <user choice>
    - Share settings: Yes/No
# 5. Install proceeds (15-25 minutes)
# 6. Reboot to GRUB menu
# 7. Choose Gold or Server
```

### Shared Resources:

Optional shared directories:
- `/home` - User files
- `/srv` - Service data
- `/opt` - Third-party software
- `/var/lib/docker` - Container images

### Containerization Integration:

Gold can manage Server containers:
```bash
# From Gold desktop, SSH to server
ssh flashy-server

# Or use local management
systemd-nspawn -D /mnt/flashy-server

# Or through boot menu entry:
"Boot Server in Container Mode"
```

### Configuration Files:

`/etc/flashy/dual-boot.conf`:
```ini
[flashy-gold]
enabled=true
hostname=flashy-desktop
user=flashy

[flashy-server]
enabled=true
hostname=flashy-server
user=flashy
shared_home=true
shared_docker=true

[boot]
default=gold
timeout=10
```

---

## Other Gold Edition Features:

### Desktop Environment:
- **KDE Plasma** or **GNOME** (user choice during build)
- Full visual effects
- Wayland support
- Multiple workspace management

### Productivity Suite:
- LibreOffice complete
- GIMP, Inkscape, Blender
- Kdenlive video editor
- OBS Studio
- Audacity

### Development Tools:
- Full IDE support (VSCode, JetBrains)
- Docker Desktop
- Kubernetes (K3s)
- Database tools (DBeaver)
- Git GUI clients

### Gaming Support:
- Steam
- Lutris
- Wine/Proton
- GameMode
- Vulkan support

### Creative Tools:
- DaVinci Resolve support
- Ardour (DAW)
- Bitwig Studio
- Photography tools

### Web3 Integration:
- IPFS full node
- Ethereum clients
- Crypto wallets
- Decentralized app support

---

## Package Size Estimates:

- **Flashy Lite**: ~2GB (current)
- **Flashy Gold**: ~4-5GB (with dual-boot)
- **Flashy Server**: ~800MB (minimal)

---

## Build Priority:

1. ✅ Fix Flashy Lite boot issue
2. ✅ Get Lite working in VM
3. ⬜ Design Gold dual-boot installer
4. ⬜ Create server profile
5. ⬜ Implement shared settings system
6. ⬜ Test dual-boot functionality
7. ⬜ Polish installer UI

---

## Notes for Implementation:

- Use **systemd-nspawn** for container-based server access
- **GRUB** for boot menu management
- **Ansible** playbooks for syncing configs
- **Calamares** with custom modules for installer
- Test extensively in VMs before release
