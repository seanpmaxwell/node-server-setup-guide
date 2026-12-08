#!/usr/bin/env bash

# Install Node.js and npm on Ubuntu, then switch to the latest LTS using n.
set -euo pipefail
 
echo "==> Updating package lists"
sudo apt-get update
 
echo "==> Installing Node.js"
sudo apt-get install -y nodejs
node -v
 
echo "==> Installing npm"
sudo apt-get install -y npm
npm -v
 
echo "==> Installing n (Node version manager)"
sudo npm i -g n
 
echo "==> Installing the latest LTS version of Node.js"
sudo n lts
 
# Make this script forget the old location of node and npm
hash -r
 
echo "==> Installed versions"
node -v
npm -v
 
echo
echo "Done. Open a new terminal (or run: hash -r) to use the new version."
