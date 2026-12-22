# install.sh runs these scripts in alphabetical order. the 00- prefix makes sure uv is installed before any script
# that depends on it (playwright.sh, for example)
curl -LsSf https://astral.sh/uv/install.sh | sh
