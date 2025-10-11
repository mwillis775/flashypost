#!/bin/bash
# simple-video-screensaver.sh - Plays stream video with relaxing audio
# Press ANY key to exit and restore everything

VIDEO_FILE="/home/michael/Flashy/Screencast from 2025-10-09 22-06-53.webm"
AUDIO_FILE="/home/michael/Flashy/easter-eggs/as.mp3"

# Store PIDs for cleanup
VIDEO_PID=""
AUDIO_PID=""
MUTED_INPUTS=""

# Check if video exists
if [[ ! -f "$VIDEO_FILE" ]]; then
    echo "Video file not found: $VIDEO_FILE"
    exit 1
fi

# Check if audio file exists
if [[ ! -f "$AUDIO_FILE" ]]; then
    echo "Warning: Audio file not found: $AUDIO_FILE"
    echo "Continuing without audio..."
    sleep 2
    AUDIO_FILE=""
fi

# Save current volume and get list of currently playing audio
if command -v pactl >/dev/null 2>&1; then
    ORIGINAL_VOLUME=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -oP '\d+%' | head -1 | tr -d '%')
    # Save list of currently playing sink inputs
    MUTED_INPUTS=$(pactl list sink-inputs short | awk '{print $1}')
fi

# Mute all currently playing audio sources
if command -v pactl >/dev/null 2>&1; then
    # Mute each sink input
    echo "$MUTED_INPUTS" | while read -r input; do
        pactl set-sink-input-mute "$input" 1 2>/dev/null
    done
    
    # Set system volume to 50%
    pactl set-sink-volume @DEFAULT_SINK@ 50%
fi

# Cleanup function to restore everything
cleanup() {
    # Kill video player if running
    if [[ -n "$VIDEO_PID" ]]; then
        kill -9 "$VIDEO_PID" 2>/dev/null
        wait "$VIDEO_PID" 2>/dev/null
    fi
    
    # Kill audio player if running
    if [[ -n "$AUDIO_PID" ]]; then
        kill -9 "$AUDIO_PID" 2>/dev/null
        wait "$AUDIO_PID" 2>/dev/null
    fi
    
    # Kill any remaining ffplay/mpv processes
    pkill -9 ffplay 2>/dev/null
    pkill -9 mpv 2>/dev/null
    
    # Restore original volume
    if [[ -n "$ORIGINAL_VOLUME" ]] && command -v pactl >/dev/null 2>&1; then
        pactl set-sink-volume @DEFAULT_SINK@ "${ORIGINAL_VOLUME}%"
    fi
    
    # Unmute previously muted sources
    if [[ -n "$MUTED_INPUTS" ]] && command -v pactl >/dev/null 2>&1; then
        echo "$MUTED_INPUTS" | while read -r input; do
            pactl set-sink-input-mute "$input" 0 2>/dev/null
        done
    fi
    
    # Restore terminal settings
    stty sane 2>/dev/null
    clear
}

# Set trap to cleanup on exit
trap cleanup EXIT INT TERM QUIT

# Clear screen and show message
clear
echo "Enjoy your stream..."
sleep 2

# Start video and audio in background
if [[ -n "$AUDIO_FILE" ]]; then
    # Try mpv (better for this use case)
    if command -v mpv >/dev/null 2>&1; then
        # Start video player in background
        mpv --fullscreen --loop=inf --no-audio --no-terminal \
            --input-ipc-server=/tmp/mpv-socket-$$ \
            "$VIDEO_FILE" &>/dev/null &
        VIDEO_PID=$!
        
        # Start audio player in background
        mpv --no-video --loop=inf --no-terminal \
            --volume=100 \
            "$AUDIO_FILE" &>/dev/null &
        AUDIO_PID=$!
    elif command -v ffplay >/dev/null 2>&1; then
        # Fallback to ffplay
        ffplay -fs -loop 0 -an -autoexit -loglevel quiet \
            "$VIDEO_FILE" &>/dev/null &
        VIDEO_PID=$!
        
        ffplay -nodisp -loop 0 -autoexit -loglevel quiet \
            "$AUDIO_FILE" &>/dev/null &
        AUDIO_PID=$!
    else
        echo "No video player found. Install ffmpeg or mpv."
        echo "Press any key to continue..."
        read -n 1 -s
        exit 1
    fi
else
    # No audio file, play video only
    if command -v mpv >/dev/null 2>&1; then
        mpv --fullscreen --loop=inf --no-terminal \
            "$VIDEO_FILE" &>/dev/null &
        VIDEO_PID=$!
    elif command -v ffplay >/dev/null 2>&1; then
        ffplay -fs -loop 0 -autoexit -loglevel quiet \
            "$VIDEO_FILE" &>/dev/null &
        VIDEO_PID=$!
    else
        echo "No video player found. Install ffmpeg or mpv."
        echo "Press any key to continue..."
        read -n 1 -s
        exit 1
    fi
fi

# Wait for ANY keypress
# Set terminal to raw mode to capture any key immediately
stty -echo -icanon time 0 min 0 2>/dev/null

while true; do
    # Check if video/audio processes are still running
    if [[ -n "$VIDEO_PID" ]]; then
        if ! kill -0 "$VIDEO_PID" 2>/dev/null; then
            break
        fi
    fi
    
    # Read single character (non-blocking)
    char=$(dd bs=1 count=1 2>/dev/null)
    
    # If any key was pressed, exit
    if [[ -n "$char" ]]; then
        break
    fi
    
    # Small sleep to prevent CPU spinning
    sleep 0.1
done

# Cleanup will be called automatically by trap