#!/bin/bash

# Setup the Advanced Computer Lab backend and frontend repositories.
# Run this script from the AdvancedComputerLab-Docker directory.

set -e

if ! command -v git &> /dev/null; then
  echo "Error: git is not installed. Please install git first."
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR" && pwd)"
PARENT_DIR="$(dirname "$ROOT_DIR")"

cd "$PARENT_DIR"

clone_repo() {
  local url="$1"
  local dir="$2"
  if [ -d "$dir" ]; then
    echo "$dir already exists, skipping clone."
  else
    echo "Cloning $url into $dir..."
    git clone "$url" "$dir"
  fi
}

clone_repo "https://github.com/mohamedFabdrabo/AdvancedComputerLab-backend" "AdvancedComputerLab-backend"
clone_repo "https://github.com/alieldab3/AdvancedComputerLab-Frontend" "AdvancedComputerLab-Frontend"

echo ""
echo "Repositories are available as sibling folders to AdvancedComputerLab-Docker:"
echo "  $PARENT_DIR/AdvancedComputerLab-backend"
echo "  $PARENT_DIR/AdvancedComputerLab-Frontend"
echo ""
echo "Next steps:"
echo "  cd $ROOT_DIR"
echo "  cp .env.example .env"
echo "  ./start.sh"
