#!/usr/bin/env bash
#
# Installs a pinned Azure CLI from Microsoft's apt repository. Microsoft's own install script always installs the latest.
#
set -euo pipefail

AZURE_CLI_VERSION="2.94.1"

repo="https://packages.microsoft.com/repos/azure-cli"

# same fallback as Microsoft's script, for releases they don't publish packages for
. /etc/os-release
suite="${VERSION_CODENAME}"
if ! curl -fsSL -o /dev/null "${repo}/dists/${suite}/Release"; then
  case "${ID}" in
    ubuntu) suite=jammy ;;
    debian) suite=bookworm ;;
    *) echo "warning: no Azure CLI package for ${ID} ${suite}, continuing without it" >&2; exit 0 ;;
  esac
fi

sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor | sudo tee /etc/apt/keyrings/microsoft.gpg >/dev/null
sudo chmod go+r /etc/apt/keyrings/microsoft.gpg

sudo tee /etc/apt/sources.list.d/azure-cli.sources >/dev/null <<EOF
Types: deb
URIs: ${repo}/
Suites: ${suite}
Components: main
Architectures: $(dpkg --print-architecture)
Signed-by: /etc/apt/keyrings/microsoft.gpg
EOF

sudo apt-get update
sudo apt-get install -y "azure-cli=${AZURE_CLI_VERSION}-1~${suite}"
