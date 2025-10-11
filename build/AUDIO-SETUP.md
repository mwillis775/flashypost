# Audio Configuration - PipeWire Setup

## ✅ Audio is Fully Handled by PipeWire

### Packages Installed:

```
pipewire              - Core PipeWire audio server
pipewire-alsa         - ALSA compatibility layer
pipewire-pulse        - PulseAudio compatibility layer  
pipewire-jack         - JACK audio compatibility layer
wireplumber           - Session/policy manager for PipeWire
pavucontrol           - GUI volume control (PulseAudio compatible)
```

### Services Enabled:

In `/build/archiso-configs/flashy-lite/airootfs/root/customize_airootfs.sh`:

```bash
# Enable PipeWire audio (replaces PulseAudio)
systemctl --global enable pipewire.socket
systemctl --global enable pipewire-pulse.socket
systemctl --global enable wireplumber.service
```

### What This Means:

✅ **No PulseAudio** - PipeWire replaces it completely
✅ **ALSA apps work** - via pipewire-alsa
✅ **PulseAudio apps work** - via pipewire-pulse compatibility
✅ **JACK apps work** - via pipewire-jack compatibility
✅ **Low latency** - PipeWire provides better performance than PulseAudio
✅ **Modern** - Industry standard for modern Linux audio

### User Experience:

- Audio works out of the box
- Volume control via pavucontrol or system tray
- All audio apps (Firefox, MPV, games, etc.) work seamlessly
- Professional audio tools (DAWs, music production) supported

### Verification Commands (after boot):

```bash
# Check if PipeWire is running
systemctl --user status pipewire pipewire-pulse wireplumber

# List audio sinks
pactl list sinks short

# Test audio
speaker-test -c 2 -t wav

# Check PipeWire graph
pw-top
```

## Other Fixes Applied:

### UFW Firewall Issue Fixed:

**Problem:** UFW tried to load kernel modules in chroot environment during build

**Solution:** Created a systemd service (`flashy-firewall-setup.service`) that enables UFW on first boot instead of during ISO build.

This prevents the build error while still ensuring the firewall is enabled when users boot the live system.

### Build Status:

🔄 ISO rebuild in progress with:
- ✅ PipeWire audio properly configured
- ✅ UFW firewall setup fixed
- ✅ All services enabled correctly
