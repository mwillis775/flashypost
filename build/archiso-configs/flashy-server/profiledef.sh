#!/usr/bin/env bash
# shellcheck disable=SC2034

iso_name="flashy-server"
iso_label="FLASHY_SERVER_$(date +%Y%m)"
iso_publisher="Flashy OS <https://flashy-os.org>"
iso_application="Flashy OS Server Edition"
iso_version="$(date +%Y.%m.%d)"
install_dir="arch"
buildmodes=('iso')
bootmodes=('bios.syslinux' 'uefi.systemd-boot')
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86' '-b' '1M' '-Xdict-size' '1M')
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/root"]="0:0:750"
  ["/root/customize_airootfs.sh"]="0:0:755"
  ["/usr/local/bin/flashy-welcome"]="0:0:755"
  ["/usr/local/bin/install-aur-apps"]="0:0:755"
  ["/usr/local/bin/[as]"]="0:0:755"
  ["/usr/local/bin/flashy-screensaver"]="0:0:755"
  ["/usr/local/bin/flashy-installer.sh"]="0:0:755"
)
