#!/bin/bash
# Initialize persistent data directories for services
# Runtime data lives outside the stack folders (Komodo owns /opt/stacks/<stack>),
# under ${APPDATA_DIR:-/opt/appdata}/<stack>/..., which compose files bind-mount.

set -e

APPDATA_DIR="${APPDATA_DIR:-/opt/appdata}"
CREATED=0

echo "Initializing data directories under $APPDATA_DIR..."

declare -a DIRS=(
    "adguardhome/work"
    "adguardhome/config"
    "container-mgmt/dockge"
    "dashkiosk"
    "upsnap"
    "viewtube/viewtube"
    "viewtube/db"
    "viewtube/redis"
    "media-system/plex"
    "media-system/tautulli"
    "media-system/overseerr"
    "media-system/wizarr"
    "media-system/prowlarr"
    "media-system/radarr"
    "media-system/sonarr"
    "media-system/bazarr"
    "media-system/filebrowser"
    "media-system/qbt"
)

for dir in "${DIRS[@]}"; do
    full_path="$APPDATA_DIR/$dir"
    if [ ! -d "$full_path" ]; then
        mkdir -p "$full_path"
        echo "✓ Created $full_path"
        CREATED=$((CREATED + 1))
    fi
done

if [ $CREATED -eq 0 ]; then
    echo "ℹ All data directories already exist"
else
    echo "✓ Created $CREATED directories"
fi

echo ""
echo "Data directories initialized. Ready to deploy services."
