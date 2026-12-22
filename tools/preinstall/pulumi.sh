# install the cli
PULUMI_VERSION="v3.280.0"

# pulumi names its builds x64 and arm64
arch="$(dpkg --print-architecture | sed 's/amd64/x64/')"
mkdir -p ~/.pulumi/bin
curl -fsSL "https://github.com/pulumi/pulumi/releases/download/${PULUMI_VERSION}/pulumi-${PULUMI_VERSION}-linux-${arch}.tar.gz" \
  | tar -xz --strip-components=1 -C ~/.pulumi/bin

sudo ln -sf ~/.pulumi/bin/* /usr/local/bin/
