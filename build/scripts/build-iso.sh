#!/bin/bash
#
# Flashy OS ISO Build Script
# Builds bootable ISO images for all Flashy OS editions
#

set -e  # Exit on error

# Colors for output
GREEN='\033[0;32m'
AMBER='\033[0;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$(dirname "$SCRIPT_DIR")"
OUTPUT_DIR="$BUILD_DIR/output"
WORK_DIR="$BUILD_DIR/work"
VERSION=$(date +%Y.%m.%d)

# Edition to build (passed as argument)
EDITION="${1:-flashy-lite}"

# Validate edition
case "$EDITION" in
    flashy-server|server)
        EDITION="flashy-server"
        ;;
    flashy-lite|lite)
        EDITION="flashy-lite"
        ;;
    flashy-gold|gold)
        EDITION="flashy-gold"
        ;;
    *)
        echo -e "${RED}Error: Unknown edition '$EDITION'${NC}"
        echo "Valid editions: flashy-server, flashy-lite, flashy-gold"
        exit 1
        ;;
esac

CONFIG_DIR="$BUILD_DIR/archiso-configs/$EDITION"

# Flashy ASCII greeting
print_flashy() {
    echo -e "${GREEN}"
    cat << "EOF"
     ┌──────────────┐
     │   [◉◉]       │
     │    │╲╱│      │
     │   ╱│ │╲     │
     └──────────────┘
    F L A S H Y  O S
    
EOF
    echo -e "${NC}"
}

# Print section header
print_section() {
    echo -e "\n${GREEN}[◉◉] Flashy: $1${NC}\n"
}

# Print status message
print_status() {
    echo -e "${AMBER}[>]${NC} $1"
}

# Print error
print_error() {
    echo -e "${RED}[!]${NC} Error: $1"
}

# Check if running as root
check_root() {
    if [[ $EUID -ne 0 ]]; then
        print_error "This script must be run as root"
        echo "Try: sudo ./scripts/build-iso.sh $EDITION"
        exit 1
    fi
}

# Check dependencies
check_dependencies() {
    print_section "Checking build dependencies..."
    
    local deps=(archiso arch-install-scripts mkarchiso)
    local missing=()
    
    for dep in "${deps[@]}"; do
        if ! pacman -Qi "$dep" &>/dev/null; then
            missing+=("$dep")
        fi
    done
    
    if [[ ${#missing[@]} -gt 0 ]]; then
        print_error "Missing dependencies: ${missing[*]}"
        echo "Install with: sudo pacman -S ${missing[*]}"
        exit 1
    fi
    
    print_status "All dependencies installed ✓"
}

# Prepare build environment
prepare_environment() {
    print_section "Preparing build environment..."
    
    # Create output directory
    mkdir -p "$OUTPUT_DIR"
    print_status "Output directory: $OUTPUT_DIR"
    
    # Check if config exists
    if [[ ! -d "$CONFIG_DIR" ]]; then
        print_error "Configuration not found: $CONFIG_DIR"
        exit 1
    fi
    
    print_status "Using configuration: $CONFIG_DIR"
    
    # Check disk space (need at least 10GB)
    local available=$(df "$BUILD_DIR" | awk 'NR==2 {print $4}')
    if [[ $available -lt 10485760 ]]; then
        print_error "Not enough disk space (need at least 10GB free)"
        exit 1
    fi
    
    print_status "Disk space check passed ✓"
}

# Run pre-build hooks
run_pre_hooks() {
    if [[ -f "$BUILD_DIR/hooks/pre-build.sh" ]]; then
        print_section "Running pre-build hooks..."
        bash "$BUILD_DIR/hooks/pre-build.sh" "$EDITION"
    fi
}

# Build the ISO
build_iso() {
    print_section "Building $EDITION ISO..."
    print_status "This will take 15-45 minutes depending on edition"
    
    # Clean previous work directory if it exists
    if [[ -d "$WORK_DIR" ]]; then
        print_status "Cleaning previous build artifacts..."
        rm -rf "$WORK_DIR"
    fi
    
    # Run mkarchiso
    print_status "Running mkarchiso..."
    mkarchiso -v -w "$WORK_DIR" -o "$OUTPUT_DIR" "$CONFIG_DIR"
    
    if [[ $? -eq 0 ]]; then
        print_status "ISO build completed successfully! ✓"
    else
        print_error "ISO build failed"
        exit 1
    fi
}

# Run post-build hooks
run_post_hooks() {
    if [[ -f "$BUILD_DIR/hooks/post-build.sh" ]]; then
        print_section "Running post-build hooks..."
        bash "$BUILD_DIR/hooks/post-build.sh" "$EDITION" "$OUTPUT_DIR"
    fi
}

# Generate checksums
generate_checksums() {
    print_section "Generating checksums..."
    
    cd "$OUTPUT_DIR"
    local iso_file=$(ls flashy-${EDITION}*.iso 2>/dev/null | head -1)
    
    if [[ -z "$iso_file" ]]; then
        print_error "ISO file not found in $OUTPUT_DIR"
        return 1
    fi
    
    print_status "Calculating SHA256..."
    sha256sum "$iso_file" > "${iso_file}.sha256"
    
    print_status "Calculating MD5..."
    md5sum "$iso_file" > "${iso_file}.md5"
    
    print_status "Checksums generated ✓"
}

# Print build summary
print_summary() {
    print_section "Build Summary"
    
    cd "$OUTPUT_DIR"
    local iso_file=$(ls flashy-${EDITION}*.iso 2>/dev/null | head -1)
    
    if [[ -n "$iso_file" ]]; then
        local size=$(du -h "$iso_file" | cut -f1)
        local sha256=$(cat "${iso_file}.sha256" 2>/dev/null | cut -d' ' -f1)
        
        echo -e "${GREEN}╔════════════════════════════════════════════════════════════════╗${NC}"
        echo -e "${GREEN}║                    BUILD SUCCESSFUL                            ║${NC}"
        echo -e "${GREEN}╚════════════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "  Edition:   ${AMBER}$EDITION${NC}"
        echo -e "  ISO File:  ${AMBER}$iso_file${NC}"
        echo -e "  Size:      ${AMBER}$size${NC}"
        echo -e "  Location:  ${AMBER}$OUTPUT_DIR${NC}"
        echo ""
        echo -e "  SHA256:    ${GREEN}$sha256${NC}"
        echo ""
        echo -e "${GREEN}[◉◉] Flashy: \"Your ISO is ready! Time to spread some digital freedom.\"${NC}"
        echo ""
        echo "Next steps:"
        echo "  1. Test ISO: ./scripts/test-iso.sh $OUTPUT_DIR/$iso_file"
        echo "  2. Flash to USB: sudo dd if=$OUTPUT_DIR/$iso_file of=/dev/sdX bs=4M status=progress"
        echo "  3. Upload to IPFS: ipfs add $OUTPUT_DIR/$iso_file"
        echo ""
    else
        print_error "ISO file not found after build"
        exit 1
    fi
}

# Main execution
main() {
    print_flashy
    
    print_section "Starting Flashy OS build for: $EDITION"
    
    check_root
    check_dependencies
    prepare_environment
    run_pre_hooks
    build_iso
    run_post_hooks
    generate_checksums
    print_summary
    
    print_section "All done! 🎉"
}

# Run main
main
