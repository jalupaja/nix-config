#!/usr/bin/env bash
echo "deleting old generations"
sudo nix-env --delete-generations 7d
echo "garbage collection"
sudo nix-store --gc
echo "optimizing"
sudo nix-store --optimize

# docker image prune
# docker container prune
