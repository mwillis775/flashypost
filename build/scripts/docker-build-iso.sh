#!/bin/bash
#
# Build Flashy OS ISO inside Docker container
#

set -e

# Colors for output
GREEN='\033[0;32m'
AMBER='\033[0;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$(dirname "$SCRIPT_DIR")"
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

echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║      Building Flashy OS in Docker     ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
echo ""
echo -e "${AMBER}Edition: $EDITION${NC}"
echo ""

# Check if Docker image exists
if ! docker images flashy-builder | grep -q flashy-builder; then
    echo -e "${AMBER}Docker image not found. Building it now...${NC}"
    "$SCRIPT_DIR/setup-docker-builder.sh"
fi

# Create output directory
mkdir -p "$BUILD_DIR/output"

# Run the build inside Docker
echo -e "${AMBER}Starting ISO build in container...${NC}"
echo -e "${AMBER}This may take 20-60 minutes depending on your system${NC}"
echo ""

docker run --rm --privileged \
    -v "$BUILD_DIR:/build" \
    -v "$BUILD_DIR/output:/output" \
    flashy-builder \
    bash -c "
        set -e
        cd /build
        
        # Run as root for archiso
        sudo mkarchiso -v -w /tmp/work -o /output archiso-configs/$EDITION
        
        # Make output files accessible
        sudo chown -R $(id -u):$(id -g) /output
    "

if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║      ISO Build Complete! 🎉            ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "ISO location: ${AMBER}$BUILD_DIR/output/${NC}"
    ls -lh "$BUILD_DIR/output/"*.iso 2>/dev/null || echo "Listing output directory..."
    echo ""
    echo "Next steps:"
    echo -e "  ${AMBER}1.${NC} Test in VM:  ./scripts/create-test-vm.sh $EDITION"
    echo -e "  ${AMBER}2.${NC} Or use GUI:  ./scripts/vm-manager.sh"
else
    echo -e "${RED}Build failed!${NC}"
    exit 1
fi
