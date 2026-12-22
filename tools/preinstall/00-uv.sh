# install.sh runs these scripts in alphabetical order. the 00- prefix makes sure uv is installed before any script
# that depends on it (playwright.sh, for example)
UV_VERSION="0.13.15"

curl -LsSf "https://astral.sh/uv/${UV_VERSION}/install.sh" | sh
