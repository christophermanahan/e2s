#!/usr/bin/env bash

# e2s installation script

set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo "Installing e2s - EC2 Simple Selector"
echo "======================================"

# Check if running on macOS or Linux
OS="$(uname -s)"

# Determine install location
if [ "$EUID" -eq 0 ]; then
  INSTALL_DIR="/usr/local/bin"
else
  INSTALL_DIR="$HOME/.local/bin"
  mkdir -p "$INSTALL_DIR"
fi

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo -e "${YELLOW}Installing e2s to: ${INSTALL_DIR}${NC}"

# Copy or symlink
if [ -f "${INSTALL_DIR}/e2s" ]; then
  echo -e "${YELLOW}e2s already exists in ${INSTALL_DIR}${NC}"
  read -rp "Overwrite? [y/N]: " confirm
  if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
    echo "Installation cancelled"
    exit 0
  fi
  rm -f "${INSTALL_DIR}/e2s"
fi

# Create symlink
ln -s "${SCRIPT_DIR}/e2s" "${INSTALL_DIR}/e2s"
echo -e "${GREEN}✓ e2s installed successfully${NC}"

# Check dependencies
echo ""
echo "Checking dependencies..."

MISSING_DEPS=()

for cmd in aws fzf jq; do
  if ! command -v "$cmd" &> /dev/null; then
    MISSING_DEPS+=("$cmd")
    echo -e "${RED}✗ $cmd not found${NC}"
  else
    echo -e "${GREEN}✓ $cmd found${NC}"
  fi
done

if [ ${#MISSING_DEPS[@]} -gt 0 ]; then
  echo ""
  echo -e "${YELLOW}Missing dependencies: ${MISSING_DEPS[*]}${NC}"

  if [ "$OS" = "Darwin" ]; then
    echo "Install with: brew install awscli fzf jq"
  else
    echo "Please install: ${MISSING_DEPS[*]}"
  fi
  exit 1
fi

# Check optional dependency
if ! command -v session-manager-plugin &> /dev/null; then
  echo -e "${YELLOW}⚠ session-manager-plugin not found (optional for SSM connections)${NC}"
  echo "  Install: https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html"
fi

# Check if in PATH
echo ""
if [[ ":$PATH:" != *":${INSTALL_DIR}:"* ]]; then
  echo -e "${YELLOW}⚠ ${INSTALL_DIR} is not in your PATH${NC}"
  echo "  Add this to your shell config (~/.zshrc or ~/.bashrc):"
  echo "  export PATH=\"\$PATH:${INSTALL_DIR}\""
else
  echo -e "${GREEN}✓ ${INSTALL_DIR} is in PATH${NC}"
fi

echo ""
echo -e "${GREEN}Installation complete!${NC}"
echo "Run 'e2s' to get started"
