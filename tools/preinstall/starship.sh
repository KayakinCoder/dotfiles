# starship
STARSHIP_VERSION="v1.28.0"

curl -fsSL "https://github.com/starship/starship/releases/download/${STARSHIP_VERSION}/starship-$(uname -m)-unknown-linux-musl.tar.gz" \
  | sudo tar -xz --no-same-owner -C /usr/local/bin starship

# use UTF-8 so emoji and other symbols in the prompt display correctly
echo 'export LC_ALL="en_US.UTF-8"' >> ~/.bashrc

# use starship on startup
echo 'eval "$(starship init bash)"' >> ~/.bashrc
