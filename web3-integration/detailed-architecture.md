# Flashy OS Web3 Integration Architecture

## Philosophy

**"Your device, our network, everyone's cloud."**

Flashy OS challenges the corporate cloud model by creating a peer-to-peer distributed storage network. Every user contributes unused storage space and gains access to the collective vault - no monthly fees, no surveillance, no vendor lock-in.

---

## Core Components

### 1. IPFS Node (InterPlanetary File System)

Every Flashy OS installation runs a local IPFS node.

**Purpose:**
- Distributed file storage and sharing
- Content-addressed data (files identified by hash, not location)
- Automatic redundancy across the network
- No single point of failure

**Configuration:**
```bash
# IPFS daemon runs as system service
systemctl status flashy-ipfs

# Default allocation: 10GB of user storage
# Located at: /var/lib/ipfs/datastore
```

**User Benefits:**
- Store files that persist even if your device dies
- Share files without corporate intermediaries
- Access files from any Flashy OS device
- Automatic encryption and deduplication

### 2. Flashy Blockchain

Custom blockchain built on proven technology (Ethereum-based).

**Purpose:**
- Track storage contributions and usage
- Reward contributors with FLASHY tokens
- Verify package integrity (cryptographic signatures)
- Enable decentralized governance (DAO voting)

**Technical Stack:**
```
Consensus: Proof of Storage + Proof of Stake hybrid
Block Time: 15 seconds
Token: FLASHY (utility token)
Smart Contracts: Solidity-based
```

**Node Types:**
- **Light Node**: All installations (verifies, doesn't mine)
- **Full Node**: Server edition (stores full blockchain)
- **Mining Node**: Optional (validates transactions, earns rewards)

### 3. Flashy Vault (Distributed Cloud Storage)

User-facing interface for the distributed storage network.

**Features:**
- Drag-and-drop file uploads
- Automatic encryption (client-side)
- Selective sync (choose what to replicate locally)
- Shared folders (invite-only, encrypted)
- Version history (previous file versions preserved)

**Access Methods:**
- GUI: `flashy-vault` desktop app
- CLI: `fv upload file.txt`
- FUSE: Mount as filesystem `/mnt/flashy-vault`
- Web: Access via local gateway `http://localhost:5001`

### 4. Token Economics

**FLASHY Token Distribution:**
```
Total Supply: 100,000,000 FLASHY
- 40% Storage rewards (earned by contributing space)
- 30% Community treasury (DAO-controlled)
- 20% Development fund (core team)
- 10% Initial distribution (early adopters)
```

**Earning FLASHY:**
1. **Storage Contribution**: Earn tokens by hosting other users' data
   - 1 GB/month = ~10 FLASHY
   - Payment happens automatically via smart contracts

2. **Package Maintenance**: Developers earn for maintaining packages
   - Based on download count and community votes

3. **Network Participation**: Light rewards for running a full node
   - Helps strengthen the network

**Using FLASHY:**
- Pay for **premium storage** beyond free tier (100GB free)
- Vote on **DAO proposals** (1 token = 1 vote)
- Tip **package maintainers** and contributors
- Exchange for other crypto (integrated DEX)

---

## Storage Tiers

### Free Tier (No FLASHY Required)
```
Storage: 100GB
Bandwidth: Unlimited
Speed: Standard
Availability: Best effort
Retention: 6 months inactive = deletion warning
```

### Premium Tier (Paid in FLASHY)
```
Storage: Unlimited
Bandwidth: Unlimited  
Speed: Priority
Availability: 99.9% uptime guarantee
Retention: Permanent (until you delete)
Cost: 100 FLASHY/TB/month
```

**Earning Free Storage:**
Contribute 200GB = Get 100GB premium storage free

---

## Privacy & Security

### Encryption
```
1. Client-side encryption (AES-256)
2. You control the keys (never leaves your device)
3. Zero-knowledge architecture (we can't see your files)
4. Optional: Share keys for collaborative folders
```

### Data Redundancy
```
- Minimum 3 copies across different nodes
- Geographic distribution (if available)
- Automatic re-replication if node goes offline
- Checksums verify integrity on every access
```

### Identity & Authentication
```
- Decentralized Identity (DID) standard
- No email or personal info required
- Recovery via seed phrase (like crypto wallets)
- Optional: Link multiple devices to one identity
```

---

## Network Participation

### Contributing Storage

**1. Set Contribution Limit:**
```bash
flashy-vault config --contribute 50GB
```

**2. Monitor Earnings:**
```bash
flashy-vault stats
# Output:
# Contributing: 50GB (42GB used)
# Earned today: 1.2 FLASHY
# Total earned: 458 FLASHY
# Network peers: 12,847
```

**3. Withdraw Earnings:**
```bash
flashy-vault withdraw --address 0x1234...
# Sends FLASHY to your external wallet
```

### Running a Full Node (Advanced)

**Requirements:**
- 500GB+ storage for blockchain
- Stable internet connection
- Always-on server

**Setup:**
```bash
sudo pacman -S flashy-full-node
sudo systemctl enable flashy-blockchain
sudo systemctl start flashy-blockchain
```

**Benefits:**
- Stronger network = better for everyone
- Slightly higher token rewards
- Support decentralization
- Help verify transactions

---

## Package Distribution via IPFS

### Traditional Package Managers
```
Problem: Central mirrors can go down or censor packages
Problem: Maintainers rely on corporate infrastructure
Problem: Bandwidth costs for popular packages
```

### Flashy's Solution
```
1. Packages published to IPFS (identified by content hash)
2. Distributed across all Flashy nodes
3. pacman pulls from nearest/fastest peer
4. Automatic verification (hash-based integrity)
5. Censorship-resistant (no single authority)
```

**Example Package Install:**
```bash
# Traditional Arch
sudo pacman -S firefox
# Downloads from: mirror.kernel.org

# Flashy OS
sudo pacman -S firefox
# Downloads from: ipfs://QmXyz... (nearest peer)
# Falls back to traditional mirror if needed
```

**For Package Maintainers:**
```bash
# Publish package to Flashy network
flashy-publish my-package-1.0.pkg.tar.zst

# Output:
# IPFS Hash: QmAbC123...
# Smart contract updated
# Earnings: 0.5 FLASHY per 1000 downloads
```

---

## Governance (DAO)

**Flashy Improvement Proposals (FIPs):**

Any FLASHY holder can propose changes:
- Add/remove packages from official repos
- Adjust token economics
- Fund development projects
- Change network parameters

**Voting:**
```bash
# List active proposals
flashy-dao list

# Vote on proposal
flashy-dao vote FIP-42 --yes

# Voting power = FLASHY tokens held
# Proposal passes with >50% approval
```

**Recent FIPs:**
- FIP-12: Increase storage rewards by 20% ✅ Passed
- FIP-18: Fund Bitcoin Core integration ✅ Passed  
- FIP-23: Add AI model hosting to Vault ⏳ Voting

---

## Anti-Surveillance Features

### No Corporate Middlemen
- No Google Drive scanning your files
- No Microsoft reading your documents
- No Amazon profiling your usage
- **You own your data, period.**

### Tor Integration (Optional)
```bash
# Route Flashy traffic through Tor
flashy-vault config --enable-tor

# Benefits:
# - Hide your IP from network peers
# - Access network from restricted countries
# - Extra privacy layer
```

### Warrant Canary
```
Flashy Foundation Warrant Canary
Last updated: [DATE]

We have NOT received:
✓ National Security Letters
✓ Gag orders
✓ Warrants for user data
✓ Requests to compromise encryption

This canary will be updated monthly.
```

---

## Real-World Use Cases

### 1. Backup Your Life
```bash
# Backup all your documents
fv upload ~/Documents --recursive --encrypt

# Access from any Flashy device
fv download ~/Documents
```

### 2. Share Large Files
```bash
# Share 10GB video project
fv share video-project.mp4

# Output: flashy://QmXyz123...
# Send link to collaborators (works on any Flashy OS)
```

### 3. Collaborate on Code
```bash
# Shared dev folder (encrypted for team)
fv create-shared dev-project --members alice,bob,charlie

# Everyone syncs automatically
fv sync dev-project
```

### 4. Host a Website
```bash
# Deploy static site to IPFS
fv publish-site ./my-website/

# Output: ipfs://QmWebsite123...
# Accessible via: https://my-site.flashy.network
```

### 5. Distribute Your App
```bash
# Package your app
flashy-package create my-app

# Publish to Flashy repos
flashy-publish my-app

# Users install with:
sudo pacman -S my-app
```

---

## Opt-Out Option

**Don't want Web3?**

No problem. Web3 features are optional:

```bash
# Disable Web3 entirely
sudo systemctl disable flashy-ipfs
sudo systemctl disable flashy-blockchain

# Flashy OS works perfectly as a normal Arch distro
# Just without the distributed cloud features
```

**Philosophy:** Freedom means choice, including the freedom to opt out.

---

## Future Roadmap

### Phase 1 (Launch - Current)
- ✅ IPFS integration
- ✅ Basic token economics
- ✅ Flashy Vault GUI
- ✅ Package distribution

### Phase 2 (6 months)
- 🔄 Mobile app (Android/iOS sync)
- 🔄 Cross-platform (Flashy Vault for Windows/Mac)
- 🔄 Enhanced DAO governance
- 🔄 Desktop widgets and notifications

### Phase 3 (12 months)
- 📋 AI model hosting (run LLMs on distributed network)
- 📋 Decentralized git (GitHub alternative)
- 📋 Mesh networking (peer-to-peer local networks)
- 📋 Smart contract marketplace

---

## Technical Specifications

### Network Protocol
```
Transport: libp2p (Ethereum's networking stack)
Discovery: mDNS (local) + DHT (global)
NAT Traversal: Hole-punching + UPnP
Ports: 4001 (IPFS), 8545 (Blockchain RPC)
```

### Storage Format
```
Chunking: 256KB blocks
Hashing: SHA-256
Compression: LZ4 (optional, user-configurable)
Encryption: AES-256-GCM
```

### API Access
```javascript
// JavaScript SDK
import { FlashyVault } from 'flashy-sdk';

const vault = new FlashyVault();
await vault.upload('file.txt');
const files = await vault.list();
```

```python
# Python SDK
from flashy_sdk import Vault

vault = Vault()
vault.upload('file.txt')
files = vault.list()
```

---

*"No corporations. No surveillance. Just people helping people."*