#!/bin/bash
# Generate placeholder wallpaper for Flashy OS
# This creates a simple green terminal-style wallpaper

# Check if ImageMagick is installed
if ! command -v convert &> /dev/null; then
    echo "ImageMagick not installed. Installing..."
    sudo pacman -S --noconfirm imagemagick
fi

# Create wallpaper for each edition
for edition in flashy-gold flashy-lite; do
    output_dir="build/archiso-configs/$edition/airootfs/usr/share/backgrounds/flashy"
    output_file="$output_dir/flashy-terminal.png"
    
    echo "Creating wallpaper for $edition..."
    
    # Create terminal-style wallpaper
    convert -size 1920x1080 \
        -define gradient:angle=180 \
        gradient:'#001100'-'#000800' \
        -pointsize 120 \
        -font DejaVu-Sans-Bold \
        -fill '#00ff4180' \
        -gravity center \
        -annotate +0-200 "FLASHY OS" \
        -pointsize 48 \
        -fill '#00cc3360' \
        -annotate +0-50 "⚡ Digital Freedom ⚡" \
        -pointsize 32 \
        -fill '#00883330' \
        -annotate +0+50 "[◉◉]" \
        "$output_file"
    
    echo "✓ Created: $output_file"
done

echo ""
echo "Wallpapers created successfully!"
echo "To use custom artwork, replace these files with your own designs."
