# Flashy OS Server Edition

Minimal headless system for servers, mining nodes, and infrastructure.

## Features

- **Headless** - No desktop environment
- **Docker ready** - Containerization support
- **Web3 stack** - IPFS, mining tools
- **Security hardened** - UFW, Fail2ban, WireGuard
- **Monitoring** - Prometheus, Grafana
- **Size:** ~1.5GB ISO, ~3GB installed

## Package Highlights

- PostgreSQL, Redis, MariaDB
- Nginx with Certbot
- Docker & Docker Compose
- IPFS node
- Mining tools (XMRig, etc.)
- Python, Node.js, Rust, Go

## Default User

- Username: `flashy`
- Password: `flashy`
- SSH enabled on port 22

## Build

```bash
cd /home/michael/Flashy/build
sudo ./scripts/build-iso.sh flashy-server
```

---

**[◉◉] Flashy: "Perfect for dedicated servers and mining rigs!"**
