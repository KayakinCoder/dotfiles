# Playwright's interactive CLI, set up for these containers. The browser stays open between commands.
#
# Installed to /usr/local/bin/browser-cli by tools/preinstall/playwright.sh, which adds the lines above this one.
#
# Without the config file the CLI looks for desktop Chrome, blocks file:// pages, and turns on Chromium's sandbox, which
# most containers don't allow.
export PLAYWRIGHT_MCP_CONFIG="${PLAYWRIGHT_MCP_CONFIG:-$HOME/.config/browser-cli/config.json}"

exec "$PLAYWRIGHT" cli "$@"
