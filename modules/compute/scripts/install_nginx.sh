#!/bin/bash

# This is used for now to testing the backend tier then replace with actual application code.

set -euxo pipefail
export DEBIAN_FRONTEND=noninteractive

apt-get -o DPkg::Lock::Timeout=120 update -y
apt-get -o DPkg::Lock::Timeout=120 install -y nginx
systemctl enable --now nginx

# This helps to render the paragraph using nginx.
echo "<h1>This is the project where I build my infra with Terraform modules :)</h1>" > /var/www/html/index.html