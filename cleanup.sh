#!/usr/bin/env bash

# Exit on error
set -e

echo "Starting deep Nix cleanup..."

# Remove all old system generations
echo "Removing old system generations..."
sudo nix-env --delete-generations +1 --profile /nix/var/nix/profiles/system

# Remove all old user generations
echo "Removing user generations..."
nix-env --delete-generations +1

# Collect garbage (deletes unreachable store paths)
echo "Collecting garbage..."
sudo nix-collect-garbage -d
nix-collect-garbage -d

# Optimize the nix store (deduplicate files) - Optional as it takes a long time
read -p "Do you want to optimize the Nix store? (This can take a long time) [y/N] " opt_choice
case "$opt_choice" in 
  [yY][eE][sS]|[yY]) 
    echo "Optimizing nix store..."
    sudo nix-store --optimize
    ;;
  *)
    echo "Skipping store optimization."
    ;;
esac

# Use nh if available for final management
if command -v nh &> /dev/null; then
    echo "Running nh clean..."
    nh clean all --keep 3
fi

echo "Cleanup complete! Your Nix store is now lean."
echo "To re-apply your config, run: ./install.sh"
