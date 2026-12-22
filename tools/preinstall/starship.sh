# starship
curl -sS https://starship.rs/install.sh | sh -s -- -y

# use UTF-8 so emoji and other symbols in the prompt display correctly
echo 'export LC_ALL="en_US.UTF-8"' >> ~/.bashrc

# use starship on startup
echo 'eval "$(starship init bash)"' >> ~/.bashrc
