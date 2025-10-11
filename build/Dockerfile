FROM archlinux:latest

# Update system and install dependencies
RUN pacman -Syu --noconfirm && \
    pacman -S --noconfirm archiso git base-devel sudo grub

# Create a non-root user for building
RUN useradd -m -G wheel -s /bin/bash builder && \
    echo '%wheel ALL=(ALL) NOPASSWD: ALL' >> /etc/sudoers

# Set working directory
WORKDIR /build

# Switch to builder user
USER builder

# Entry point
CMD ["/bin/bash"]
