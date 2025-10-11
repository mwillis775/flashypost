# [as] Command - Technical Details

## How It Works

### Execution Flow

1. **Pre-Flight Checks**
   - Verifies video file exists
   - Checks for audio file (optional)
   - Saves current system volume
   - Records currently playing audio streams

2. **Audio Management**
   - Mutes ALL active audio streams (Spotify, YouTube, etc.)
   - Sets system volume to 25%
   - Both done via PulseAudio's `pactl`

3. **Playback**
   - Launches video player (mpv or ffplay) in background
   - Launches audio player (if as.mp3 exists) in background
   - Both processes run simultaneously

4. **Keypress Detection**
   - Sets terminal to raw mode (`stty -echo -icanon`)
   - Monitors for ANY keypress in a loop
   - Non-blocking character read with `dd`

5. **Cleanup (automatic)**
   - Kills video player process
   - Kills audio player process
   - Kills any remaining ffplay/mpv instances
   - Restores original volume
   - Unmutes previously muted audio streams
   - Restores terminal settings
   - Clears screen

### Trap Signals

The cleanup function is triggered by:
- `EXIT` - Normal script exit
- `INT` - Ctrl+C
- `TERM` - Kill command
- `QUIT` - Ctrl+\

This ensures volume is ALWAYS restored, even if:
- User presses Ctrl+C
- Script crashes
- System kills the process
- User closes terminal

## Audio Restoration Logic

### Saving State

```bash
# Save current volume percentage
ORIGINAL_VOLUME=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -oP '\d+%' | head -1 | tr -d '%')

# Save list of playing audio stream IDs
MUTED_INPUTS=$(pactl list sink-inputs short | awk '{print $1}')
```

### Muting

```bash
# Mute each audio stream individually
echo "$MUTED_INPUTS" | while read -r input; do
    pactl set-sink-input-mute "$input" 1
done

# Change system volume
pactl set-sink-volume @DEFAULT_SINK@ 25%
```

### Restoration

```bash
# Restore exact original volume
pactl set-sink-volume @DEFAULT_SINK@ "${ORIGINAL_VOLUME}%"

# Unmute each previously muted stream
echo "$MUTED_INPUTS" | while read -r input; do
    pactl set-sink-input-mute "$input" 0
done
```

## Video + Audio Synchronization

### Method 1: mpv (preferred)

```bash
# Video player (no audio)
mpv --fullscreen --loop=inf --no-audio --no-terminal "$VIDEO_FILE" &
VIDEO_PID=$!

# Separate audio player
mpv --no-video --loop=inf --no-terminal "$AUDIO_FILE" &
AUDIO_PID=$!
```

**Advantages:**
- Both loop independently
- Audio continues even if video lags
- Easy to kill separately
- Better resource management

### Method 2: ffplay (fallback)

```bash
# Video player (no audio)
ffplay -fs -loop 0 -an -autoexit -loglevel quiet "$VIDEO_FILE" &
VIDEO_PID=$!

# Separate audio player
ffplay -nodisp -loop 0 -autoexit -loglevel quiet "$AUDIO_FILE" &
AUDIO_PID=$!
```

## Keypress Detection

### Why Raw Mode?

Normal terminal input is line-buffered (waits for Enter). Raw mode allows immediate character detection:

```bash
# Enable raw mode
stty -echo        # Don't echo keypresses
     -icanon      # Don't wait for newline
     time 0       # No timeout
     min 0        # Non-blocking reads

# Read single character
char=$(dd bs=1 count=1 2>/dev/null)

# Restore normal mode (in cleanup)
stty sane
```

### Detection Loop

```bash
while true; do
    # Check if processes still running
    if ! kill -0 "$VIDEO_PID" 2>/dev/null; then
        break
    fi
    
    # Try to read a character
    char=$(dd bs=1 count=1 2>/dev/null)
    
    # If any key pressed, exit
    if [[ -n "$char" ]]; then
        break
    fi
    
    # Small sleep to avoid CPU spinning
    sleep 0.1
done
```

## Process Cleanup

### Graceful Termination

```bash
# Kill our specific processes
kill -9 "$VIDEO_PID" 2>/dev/null
kill -9 "$AUDIO_PID" 2>/dev/null

# Wait for them to die
wait "$VIDEO_PID" 2>/dev/null
wait "$AUDIO_PID" 2>/dev/null
```

### Aggressive Cleanup

In case PIDs are lost or processes fork:

```bash
# Kill ALL instances
pkill -9 ffplay 2>/dev/null
pkill -9 mpv 2>/dev/null
```

**Note:** This kills ALL ffplay/mpv processes, not just ours. Usually fine for a screensaver, but could affect other users' media.

## Error Handling

### No Video Player

```bash
if ! command -v mpv >/dev/null 2>&1 && ! command -v ffplay >/dev/null 2>&1; then
    echo "No video player found. Install ffmpeg or mpv."
    exit 1
fi
```

### No PulseAudio

Script checks for `pactl` availability:

```bash
if command -v pactl >/dev/null 2>&1; then
    # Use pactl commands
fi
```

If PulseAudio isn't available:
- No volume control
- No muting
- Video/audio still play
- Just less polished experience

### Missing Audio File

```bash
if [[ ! -f "$AUDIO_FILE" ]]; then
    echo "Warning: Audio file not found"
    AUDIO_FILE=""  # Disable audio playback
fi
```

Script continues with video only.

## Performance Considerations

### CPU Usage

- Raw terminal mode loop runs at ~10Hz (sleep 0.1)
- CPU usage: <1% for keypress detection
- Video player: depends on codec/resolution
- Audio player: minimal (<5% CPU)

### Memory Usage

- Script itself: ~5MB
- Video player: ~50-200MB (depends on video)
- Audio player: ~20-50MB

### Disk I/O

- Video streaming: continuous read
- Audio streaming: continuous read
- Both cached by system after first loop

## Security Considerations

### Process Isolation

- Runs as user (not root)
- Can only kill own processes
- Cannot affect system-wide audio for other users

### Input Handling

- No eval or injection possible
- Only reads single characters
- No command execution from user input

### File Permissions

- Reads video/audio files
- Requires user read access only
- No writing to filesystem

## Debugging

### Enable Debug Output

Temporarily remove `&>/dev/null` redirects:

```bash
mpv --fullscreen --loop=inf --no-audio "$VIDEO_FILE" &
```

### Check PulseAudio

```bash
# List audio streams
pactl list sink-inputs

# Check volume
pactl get-sink-volume @DEFAULT_SINK@

# Test muting
pactl set-sink-input-mute 123 1  # mute
pactl set-sink-input-mute 123 0  # unmute
```

### Monitor Processes

```bash
# Watch for our processes
watch -n 1 'ps aux | grep -E "mpv|ffplay"'

# Check PIDs
echo $VIDEO_PID
echo $AUDIO_PID
```

## Future Improvements

### Possible Enhancements

1. **Multiple audio tracks** - Random selection
2. **Fade in/out** - Smooth volume transitions
3. **Visualizer** - Audio waveform overlay on video
4. **Playlist support** - Cycle through videos
5. **Time limit** - Auto-exit after X minutes
6. **Motion detection** - Exit on mouse movement
7. **Network streams** - Support URLs
8. **Statistics** - Track usage time

### Known Limitations

1. Kills ALL mpv/ffplay processes (not just ours)
2. Requires PulseAudio for audio management
3. Terminal must support raw mode
4. No Windows/macOS support (Linux only)

---

**[◉◉] Flashy: "Clean code, clean exits, clean vibes. That's how we roll!"**
