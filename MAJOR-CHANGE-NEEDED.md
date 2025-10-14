# MAJOR CHANGE NEEDED: Make Flashy a first-class LFS-based Linux distribution

This project will move from an Arch-based remaster to a full Linux From Scratch (LFS) distribution that looks, feels, and behaves like a high-tier, polished Linux distro — with an easy, friendly installer, stable releases, robust update tooling, and the Flashy identity baked in.

Summary
-------
Flashy will be re-architected so the final product is a clean LFS-built operating system with:

- A full toolchain and package set built from source (LFS + BLFS where appropriate)
- A modern, easy-to-use graphical and CLI installer that installs the LFS system with minimal user friction
- Branded user experience (mascot, themes, wallpapers, terminal) integrated throughout the OS
- Reproducible builds, signed releases, and a straightforward update path for users

This document explains the goals, acceptance criteria, migration phases, repo changes, timelines, and concrete steps to get there while keeping costs minimal.

Goals & Acceptance Criteria
--------------------------
Goals:
- Provide a polished LFS distribution that is suitable for daily use (desktop, workstation, and server editions).
- Offer an installer that non-experts can use: guided defaults + advanced options.
- Maintain reproducible builds and distribute ISOs/packages for free via GitHub Releases + IPFS.

Acceptance criteria (how we know it's "done"):
1. Bootable ISOs for `flashy-server`, `flashy-lite`, and `flashy-gold` produced from LFS build scripts.
2. Installer (`flashy-installer`) can install a working system from the live ISO with UEFI and BIOS support, partitioning, and optional encryption.
3. Core Flashy packages (themes, mascot, flashy-welcome, flashy-terminal) are built from source and included in official output.
4. Releases are reproducible and checksummed; ISOs are signed with the Flashy GPG key and published to GitHub Releases (and optionally IPFS).
5. Basic updatable package workflow: rebuild-only-what's-needed for security patches and publish updated packages/ISOs.

Risks & Tradeoffs
-----------------
- More initial engineering effort: LFS builds are intensive and need a maintained toolchain.
- Longer build times and storage needs (recommendation: 16GB RAM, 100GB+ disk for multi-edition development).
- Increased maintenance responsibility: you must track CVEs and rebuild packages when necessary.

Phased Migration Plan (concrete)
--------------------------------
Phase 0 — Prep & Vision (1 week)
- Finalize scope: which editions, target hardware, and what Flashy must include (GNOME/Plasma/XFCE options).
- Add `MAINTAINERS.md` and document roles (build maintainer, release manager, security responder).

Phase 1 — Toolchain & Reproducible Builds (2–5 weeks)
- Implement `lfs/scripts/build-toolchain.sh` following the LFS book (pin versions and checksums).
- Keep source tarballs in `lfs/sources/` and record manifests `lfs/manifests/`.
- Implement deterministic build flags and minimal build environment cleanup to improve reproducibility.

Phase 2 — Package Layer & Flashy Core Packages (2–4 weeks)
- Port Flashy-specific projects into `packages/` with simple build scripts (Makefile or `build.sh`).
- Implement `lfs/scripts/build-package.sh` that stages packages into a rootfs image.
- Adopt BLFS recipes for desktop stacks (Xorg/Wayland, GNOME/Plasma) selectively.

Phase 3 — Editions, Live Image, and Installer (3–6 weeks)
- Create edition manifests: `lfs/config/{server, lite, gold}.list` describing packages and services.
- Implement `lfs/scripts/make-live-iso.sh` to:
   1. Create a clean rootfs for the live environment.
   2. Produce a compressed squashfs and an initramfs that mounts and pivots to it.
   3. Assemble bootloader payloads for UEFI and BIOS (GRUB + systemd-boot/syslinux as needed).
- Rework `distro/flashy-installer.sh` to install from the LFS rootfs. Provide a single command/GUI option "Install Flashy" that guides through partitioning, encryption, user setup, and final configuration.

Phase 4 — CI, Caching, Signing & Releases (2–3 weeks)
- Add GitHub Actions workflows that:
   - Build the toolchain and cache compiled artifacts (use `actions/cache` and artifact uploads).
   - Build per-edition rootfs and ISOs only on tags/releases or manual workflow dispatch.
   - Run smoke-tests on QEMU to verify boot and basic services.
   - Upload ISOs and signatures to GitHub Releases.
- Provide a reproducible release checklist and signing procedures.

Phase 5 — Maintenance, Security & Community (ongoing)
- Create a simple package update process: rebuild affected packages, run tests, and publish patches or new ISOs.
- Publish `SECURITY.md` and set up vulnerability reporting.
- Encourage community builds and mirrors (IPFS, GitHub Pages, volunteers).

Repo Layout (finalized)
-----------------------
```
flashy/
├── build/                          # Deprecated Arch configs (kept for reference)
├── distro/                         # Installer UX and scripts (installer rewritten for LFS)
├── lfs/
│   ├── README.md                   # LFS build overview
│   ├── manifests/                  # Per-edition manifests + build manifests
│   ├── scripts/
│   │   ├── build-toolchain.sh
│   │   ├── build-rootfs.sh
│   │   ├── build-package.sh
│   │   ├── prepare-edition.sh
│   │   └── make-live-iso.sh
│   ├── config/
│   │   ├── server.list
│   │   ├── lite.list
│   │   └── gold.list
│   ├── sources/                     # Source tarballs or URL+checksum files
│   ├── patches/
│   └── output/                      # ISOs, logs, caches
├── packages/                        # Flashy-specific source packages with build scripts
├── docs/
├── .github/workflows/               # CI: build, smoke-test, release
└── MAJOR-CHANGE-NEEDED.md
```

Installer UX Requirements (must-haves)
--------------------------------------
- One-click / one-command install from the live environment (GUI + TUI): big green "Install Flashy" button.
- Guided default flow: automatic partitioning (with recommended LUKS encryption option), timezone, keyboard, single-user creation, and GRUB install.
- Advanced flow: manual partition editor, custom bootloader options, LVM, and RAID support.
- Post-install first-boot wizard: enable optional features (Web3, telemetry opt-in/opt-out, update frequency, mascot personalization).
- Clear rollback & rescue mode: easy way to drop to a live environment and recover a broken system.

Testing & Validation Criteria
-----------------------------
- Each ISO boots in both BIOS and UEFI in QEMU.
- Installer completes unattended install in a scripted VM and results in a bootable system.
- Core services start and the desktop environment launches (for Lite/Gold).
- Smoke tests: network up, package manager functional, and user login works.

Build Reproducibility & Signing
-------------------------------
- Store exact source URLs and SHA256 checksums in `lfs/sources/` and `lfs/manifests/`.
- Provide `lfs/scripts/verify-manifest.sh` to check all files before build.
- Sign final ISOs and manifests with a dedicated Flashy GPG key; publish public key and verification instructions.

Cost-Effective Distribution Strategy
-----------------------------------
- Use GitHub Releases for ISO hosting (free for public repos). Add checksums and GPG signatures.
- Publish packages and manifests to GitHub Pages or IPFS for redundancy.
- Use GitHub Actions with caching to avoid constant rebuilds and reduce CI minutes.

Concrete Next Steps (immediate)
------------------------------
1. Update this repo: add `lfs/` scaffolding and `MAINTAINERS.md`.
2. Implement a minimal `lfs/scripts/build-toolchain.sh` (proof-of-concept that builds binutils/gcc/glibc) and commit sources manifest.
3. Implement `lfs/scripts/make-live-iso.sh` minimal POC that packages an existing rootfs into an ISO so the installer work can begin.
4. Add GitHub Actions workflow to run the POC toolchain/ISO builders on manual dispatch.

If you want, I will scaffold the `lfs/` directory and create the two POC scripts (`build-toolchain.sh` and `make-live-iso.sh`) plus a manual workflow file in `.github/workflows/lfs-poc.yml` so you can start iterating. Reply with which POC you'd like first: toolchain or ISO builder.

----

This file now clearly states the vision: Flashy will be an LFS-based, high-tier distribution with a polished installer and release process. The rest is a concrete migration plan and acceptance criteria to track progress.
