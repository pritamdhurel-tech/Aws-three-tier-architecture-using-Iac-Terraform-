#!/bin/bash

set -euxo pipefail

# Update package index and install prerequisites
sudo apt-get update
sudo apt-get install -y ca-certificates curl

# Add Docker's official GPG key
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# Add the repository to Apt sources
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

apt-get update -y

# Install Docker
apt-get install -y docker-ce docker-ce-cli \
containerd.io docker-buildx-plugin \
docker-compose-plugin

# Start Docker
systemctl enable docker
systemctl start docker

# Allow ubuntu user to run Docker
usermod -aG docker ubuntu

# Running the nginx using docker
docker run -d \
  --name backend \
  --restart unless-stopped \
  -p 8000:80 \
  nginx

EOF


