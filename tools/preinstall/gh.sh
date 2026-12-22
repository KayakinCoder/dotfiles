# github cli. its aliases are in /.config/gh/config.yml
GH_VERSION="2.107.0"

gh_build="gh_${GH_VERSION}_linux_$(dpkg --print-architecture)"
curl -fsSL "https://github.com/cli/cli/releases/download/v${GH_VERSION}/${gh_build}.tar.gz" \
  | sudo tar -xz --no-same-owner --strip-components=2 -C /usr/local/bin "${gh_build}/bin/gh"
