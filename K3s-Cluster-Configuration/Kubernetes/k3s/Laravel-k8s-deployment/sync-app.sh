#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m'

# Load configuration
if [ -f "config.env" ]; then
    source config.env
else
    echo -e "${RED}${BOLD}Error: config.env not found!${NC}"
    echo -e "Please create config.env with your SFTP credentials"
    exit 1
fi

# Generate SSH key if not present
if [ ! -f "$HOME/.ssh/id_rsa.pub" ]; then
    echo -e "${BLUE}${BOLD}SSH key not found. Generating a new SSH key...${NC}"
    mkdir -p "$HOME/.ssh"
    ssh-keygen -t rsa -b 4096 -f "$HOME/.ssh/id_rsa" -N "" -C "${USER}@$(hostname)"
    if [ $? -ne 0 ]; then
        echo -e "${RED}${BOLD}Error: SSH key generation failed!${NC}"
        exit 1
    fi
    echo -e "${GREEN}${BOLD}SSH key generated at $HOME/.ssh/id_rsa.pub${NC}"
fi



# copy ssh key to ftp server
echo -e "${BLUE}${BOLD}Sending SSH key to ${FTP_USER}@${FTP_HOST}...${NC}"
sshpass -f $FTP_PASS ssh-copy-id $FTP_USER@$FTP_HOST
if [ $? -ne 0 ]; then
    echo -e "${RED}${BOLD}Error: Failed to copy SSH key to remote host!${NC}"
    exit 1
fi
echo -e "${GREEN}${BOLD}SSH key successfully copied!${NC}"

# Default app
APP_NAME=${APP_NAME:-"app1"}
SRC_DIR="src"

# Create src directory if it doesn't exist
mkdir -p ${SRC_DIR}

# Update sync path to include app name
SYNC_PATH="${FTP_PATH}/${FTP_USER}/${APP_NAME}"

# Sync from FTP server using sshpass with verbose output
echo -e "${BLUE}${BOLD}Syncing ${CLIENT}/${APP_NAME} files...${NC}"
sshpass -p "${FTP_PASS}" rsync -avz --delete \
    "${FTP_USER}@${FTP_HOST}:${SYNC_PATH}" \
    "${SRC_DIR}/" || {
        echo -e "${RED}${BOLD}Error: Sync failed${NC}"
        exit 1
    }


# Handle .env file
if [ -f "${SRC_DIR}/.env.example" ] && [ ! -f "${SRC_DIR}/.env" ]; then
    echo -e "${BLUE}${BOLD}Creating .env file...${NC}"
    cp ${SRC_DIR}/.env.example ${SRC_DIR}/.env
fi

# Verify sync success
if [ $? -eq 0 ]; then
    echo -e "${GREEN}${BOLD}Sync completed successfully!${NC}"
else
    echo -e "${RED}${BOLD}Sync failed!${NC}"
    exit 1
fi
