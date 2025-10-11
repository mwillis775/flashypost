#!/bin/bash
#
# Manage VM snapshots
#

DISK="$(dirname "$0")/disk.qcow2"
ACTION="$1"
SNAPSHOT_NAME="${2:-snapshot-$(date +%Y%m%d-%H%M%S)}"

case "$ACTION" in
    create|c)
        echo "Creating snapshot: $SNAPSHOT_NAME"
        qemu-img snapshot -c "$SNAPSHOT_NAME" "$DISK"
        echo "Snapshot created ✓"
        ;;
    list|l)
        echo "Snapshots in $DISK:"
        qemu-img snapshot -l "$DISK"
        ;;
    restore|r)
        if [[ -z "$2" ]]; then
            echo "Error: Snapshot name required"
            echo "Usage: $0 restore <snapshot-name>"
            exit 1
        fi
        echo "Restoring snapshot: $SNAPSHOT_NAME"
        qemu-img snapshot -a "$SNAPSHOT_NAME" "$DISK"
        echo "Snapshot restored ✓"
        ;;
    delete|d)
        if [[ -z "$2" ]]; then
            echo "Error: Snapshot name required"
            echo "Usage: $0 delete <snapshot-name>"
            exit 1
        fi
        echo "Deleting snapshot: $SNAPSHOT_NAME"
        qemu-img snapshot -d "$SNAPSHOT_NAME" "$DISK"
        echo "Snapshot deleted ✓"
        ;;
    *)
        echo "Usage: $0 {create|list|restore|delete} [snapshot-name]"
        echo ""
        echo "Examples:"
        echo "  $0 create fresh-install"
        echo "  $0 list"
        echo "  $0 restore fresh-install"
        echo "  $0 delete old-snapshot"
        exit 1
        ;;
esac
