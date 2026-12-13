#!/bin/bash

set -Eeuo pipefail

sudo apt-get update
# sudo apt-get install apt-transport-https ca-certificates curl gnupg lsb-release



# ============================================================
# Logging and Error Handling
# ============================================================


log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"
}

error_handler() {
    log "ERROR: Command failed at line ${1}"
    exit 1
}

trap 'error_handler $LINENO' ERR

# ============================================================
# Validate Privileges
# ============================================================
sudo -s 
if [[ "$(id -u)" -ne 0 ]]; then
    log "ERROR: Run this script with root privileges."
    exit 1
fi

# ============================================================
# Install Dependencies
# ============================================================

log "Updating package repositories..."

sudo apt-get update

log "Installing required packages..."

sudo apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    git \
    unzip \
    gnupg \
    software-properties-common \
    apt-transport-https \
    curl \
    lsb-release

sudo apt-get clean -y
rm -rf /var/lib/apt/lists/*


log "downloading gpg public key rings..."
gpg_ver(){
    curl -sLS https://packages.microsoft.com/keys/microsoft.asc |
    gpg --dearmor | sudo tee /etc/apt/keyrings/microsoft.gpg > /dev/null
    chmod go+r /etc/apt/keyrings/microsoft.gpg
    curl -fsSL 'https://azurecliprod.blob.core.windows.net/$root/deb_install.sh' | sudo bash
}

if [ -d  "/etc/apt/keyrings" ]; then
    gpg_ver
elif [ ! -d  "/etc/apt/keyrings" ]; then
    mkdir -p /etc/apt/keyrings
    gpg_ver
fi

# Obtain the currently installed distribution

