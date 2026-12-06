#!/bin/sh

git add .
# ".#debian" to install on a new system
sudo nixos-rebuild switch --flake .#debian --show-trace
# sudo nixos-rebuild boot --flake .# --show-trace
git restore --staged .
