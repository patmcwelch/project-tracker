#!/bin/bash
#
# Project Tracker System - Installation Script
#
# Usage: ./install.sh [--projects-dir /path/to/projects]
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Default paths
INSTALL_DIR="$HOME/.local/bin"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEFAULT_PROJECTS_DIR="$HOME/Documents/1-projects"

# Parse arguments
PROJECTS_DIR="${PROJECTS_DIR:-$DEFAULT_PROJECTS_DIR}"
while [[ $# -gt 0 ]]; do
  case $1 in
    --projects-dir)
      PROJECTS_DIR="$2"
      shift 2
      ;;
    --help)
      echo "Usage: $0 [--projects-dir /path/to/projects]"
      echo ""
      echo "Options:"
      echo "  --projects-dir  Path to your projects directory (default: ~/Documents/1-projects)"
      echo "  --help          Show this help message"
      exit 0
      ;;
    *)
      echo -e "${RED}Unknown option: $1${NC}"
      exit 1
      ;;
  esac
done

echo -e "${GREEN}Project Tracker System - Installation${NC}"
echo ""

# Check if ~/.local/bin exists
if [ ! -d "$INSTALL_DIR" ]; then
  echo -e "${YELLOW}Creating $INSTALL_DIR...${NC}"
  mkdir -p "$INSTALL_DIR"
fi

# Copy scripts
echo -e "${GREEN}Installing scripts to $INSTALL_DIR...${NC}"
for script in bin/*; do
  script_name=$(basename "$script")
  cp "$script" "$INSTALL_DIR/"
  chmod +x "$INSTALL_DIR/$script_name"
  echo "  ✓ Installed $script_name"
done

# Check if ~/.local/bin is in PATH
echo ""
if [[ ":$PATH:" != *":$INSTALL_DIR:"* ]]; then
  echo -e "${YELLOW}WARNING: $INSTALL_DIR is not in your PATH${NC}"
  echo ""
  echo "Add the following line to your shell profile (~/.zshrc or ~/.bashrc):"
  echo ""
  echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
  echo ""
else
  echo -e "${GREEN}✓ $INSTALL_DIR is in your PATH${NC}"
fi

# Check if PROJECTS_DIR exists
echo ""
if [ ! -d "$PROJECTS_DIR" ]; then
  echo -e "${YELLOW}Projects directory does not exist: $PROJECTS_DIR${NC}"
  read -p "Create it? (y/n) " -n 1 -r
  echo
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    mkdir -p "$PROJECTS_DIR"
    echo -e "${GREEN}✓ Created $PROJECTS_DIR${NC}"
  fi
fi

# Copy templates if projects directory exists
if [ -d "$PROJECTS_DIR" ]; then
  echo ""
  echo -e "${GREEN}Setting up project tracker...${NC}"

  if [ ! -f "$PROJECTS_DIR/.project-tracker.tsv" ]; then
    cp templates/.project-tracker.tsv.example "$PROJECTS_DIR/.project-tracker.tsv"
    echo "  ✓ Created .project-tracker.tsv"
  else
    echo "  ⊘ .project-tracker.tsv already exists (skipping)"
  fi

  if [ ! -f "$PROJECTS_DIR/.project-tracker-README.md" ]; then
    cp docs/QUICK_REFERENCE.md "$PROJECTS_DIR/.project-tracker-README.md"
    echo "  ✓ Created .project-tracker-README.md"
  else
    echo "  ⊘ .project-tracker-README.md already exists (skipping)"
  fi
fi

# Set PROJECTS_DIR environment variable
echo ""
if ! grep -q "PROJECTS_DIR" ~/.zshrc 2>/dev/null && ! grep -q "PROJECTS_DIR" ~/.bashrc 2>/dev/null; then
  echo -e "${YELLOW}Add this to your shell profile (~/.zshrc or ~/.bashrc):${NC}"
  echo ""
  echo "  export PROJECTS_DIR=\"$PROJECTS_DIR\""
  echo ""
else
  echo -e "${GREEN}✓ PROJECTS_DIR environment variable is already set${NC}"
fi

echo ""
echo -e "${GREEN}Installation complete!${NC}"
echo ""
echo "Next steps:"
echo "  1. Reload your shell: source ~/.zshrc (or ~/.bashrc)"
echo "  2. Verify installation: which project-view"
echo "  3. View projects: project-view"
echo "  4. Read documentation: cat $PROJECTS_DIR/.project-tracker-README.md"
echo ""
echo "Happy tracking!"
