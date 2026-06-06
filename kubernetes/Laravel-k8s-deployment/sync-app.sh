#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Load configuration - check multiple locations
CONFIG_LOADED=false

if [ -f "config.env" ]; then
    source config.env
    CONFIG_LOADED=true
elif [ -f "../config.env" ]; then
    source ../config.env
    CONFIG_LOADED=true
elif [ -f "/app/data/config.env" ]; then
    source /app/data/config.env
    CONFIG_LOADED=true
else
    echo -e "${RED}Error: config.env not found${NC}"
    exit 1
fi

# If CLIENT and APP_NAME are provided as environment variables, use them
if [ -n "$CLIENT" ] && [ -n "$APP_NAME" ]; then
    # Use environment variables
    true
else
    # Fall back to config file values
    if [ -z "$CLIENT" ]; then
        CLIENT="${FTP_USER}"
    fi
    if [ -z "$APP_NAME" ]; then
        echo -e "${RED}Error: APP_NAME not specified${NC}"
        exit 1
    fi
fi

# Validate required variables
if [ -z "$CLIENT" ] || [ -z "$APP_NAME" ] || [ -z "$FTP_HOST" ] || [ -z "$FTP_USER" ] || [ -z "$FTP_PASS" ]; then
    echo -e "${RED}Error: Missing required environment variables${NC}"
    exit 1
fi

# Configuration
SRC_DIR="src"
SYNC_PATH="${CLIENT}/${APP_NAME}"

# Create src directory if it doesn't exist
mkdir -p "${SRC_DIR}"

# Test SFTP connection first
sshpass -p "${FTP_PASS}" sftp -o StrictHostKeyChecking=no -o ConnectTimeout=10 "${FTP_USER}@${FTP_HOST}" << EOF > /dev/null 2>&1
ls ${CLIENT}/${APP_NAME}
quit
EOF

if [ $? -ne 0 ]; then
    echo -e "${RED}SFTP connection failed${NC}"
    exit 1
fi

# Clear destination directory
rm -rf "${SRC_DIR}"/*

# Sync files using SFTP
sshpass -p "${FTP_PASS}" sftp -o StrictHostKeyChecking=no "${FTP_USER}@${FTP_HOST}" << EOF > /dev/null 2>&1
cd ${SYNC_PATH}
lcd ${SRC_DIR}
get -r *
quit
EOF

if [ $? -ne 0 ]; then
    echo -e "${RED}SFTP sync failed${NC}"
    exit 1
fi

# Check if we have any files
if [ ! "$(ls -A ${SRC_DIR} 2>/dev/null)" ]; then
    echo -e "${RED}No files were synced${NC}"
    exit 1
fi

# Handle .env file
if [ -f "${SRC_DIR}/.env.example" ] && [ ! -f "${SRC_DIR}/.env" ]; then
    cp "${SRC_DIR}/.env.example" "${SRC_DIR}/.env"
fi

# Fix permissions
chmod -R 755 "${SRC_DIR}"

echo "SYNC_COMPLETE"