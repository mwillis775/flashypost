#!/bin/bash
#
# Build Flashy OS ISOs using Docker container
#

set -e

# Colors for output
GREEN='\033[0;32m'
AMBER='\033[0;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$(dirname "$SCRIPT_DIR")"

echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  Flashy OS Docker Build Environment   ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
echo ""

# Check if Docker is running
if ! docker info &>/dev/null; then
    echo -e "${RED}Error: Docker is not running or not accessible${NC}"
    echo "Please ensure Docker is running and you're in the docker group"
    echo "Run: sudo systemctl start docker"
    echo "And: sudo usermod -aG docker \$USER (then log out and back in)"
    exit 1
fi

# Build the Docker image
echo -e "${AMBER}Building Arch Linux build environment...${NC}"
cd "$BUILD_DIR"
docker build -t flashy-builder .

if [ $? -ne 0 ]; then
    echo -e "${RED}Failed to build Docker image${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Docker build environment ready!${NC}"
echo ""
echo "To build an ISO, run:"
echo -e "${AMBER}  ./scripts/docker-build-iso.sh flashy-lite${NC}"
echo ""
echo "Available editions: flashy-server, flashy-lite, flashy-gold"
