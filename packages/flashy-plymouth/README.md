Flashy Plymouth theme (minimal)
--------------------------------

This package provides a minimal, text-mode Plymouth theme that serves as a
safe fallback for installers and systems that do not have a fully-brandable
graphical initramfs. To set this theme as the default (best-effort):

  sudo plymouth-set-default-theme flashy
  sudo mkinitcpio -P   # regenerate initramfs on Arch

Note: updating the initramfs is a system-level action and may not be
appropriate for every environment; the commands above are provided as hints.
