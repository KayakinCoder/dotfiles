#!/usr/bin/env bash
#
# Installs headless Chromium through Playwright, so that agents can see the pages they build. It downloads about 275 MB
# and adds a minute or two to creating a container. Two commands use it:
#
#   # one-shot screenshot of a file or localhost URL. prints any browser errors. see --help for all options
#   page-screenshot docs/index.html -o /tmp/index.png --full-page --dark --click "button.menu"
#
#   # interactive: the browser stays open between commands. see --help for all commands
#   browser-cli open "file:///workspaces/my-repo/docs/index.html"
#   browser-cli snapshot
#   browser-cli click e12
#   browser-cli screenshot --filename=/tmp/index.png
#   browser-cli close
#
# To skip the install for a project, set the variable in its devcontainer.json:
#
#   "containerEnv": { "DOTFILES_SKIP_BROWSER": "1" }
#
# Chromium runs without its sandbox, because most containers don't allow it. It's meant for local pages only: files on
# disk or a dev server on localhost. tools/lib/CLAUDE.md tells Claude not to open anything on the web without approval.
#
# The install is skipped on distros that Playwright doesn't support, and a failure prints a warning without stopping the
# rest of the dotfiles. To upgrade, change PLAYWRIGHT_VERSION below.
#
set -uo pipefail

# the browser build is tied to this version; both are installed together, below
PLAYWRIGHT_VERSION="1.66.1"

# full path, because the PATH of the running shell doesn't pick up what 00-uv.sh just installed
UV="${HOME}/.local/bin/uv"
LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../lib/browser" && pwd)"

skip() {
  echo "browser: skipping install: $1"
  exit 0
}

# true if the pinned version is installed and the browser actually starts
browser_works() {
  [[ -x "${tool_dir}/bin/playwright" ]] || return 1
  [[ "$("${tool_dir}/bin/playwright" --version 2>/dev/null)" == "Version ${PLAYWRIGHT_VERSION}" ]] || return 1
  "${tool_dir}/bin/python" "${LIB_DIR}/page-screenshot.py" about:blank -o /tmp/browser-check.png >/dev/null 2>&1 || return 1
  rm -f /tmp/browser-check.png
}

# put the commands in /usr/local/bin, which is on PATH for every shell. the first line of each points at the pinned
# Playwright environment, so they can't pick up a different version
install_commands() {
  mkdir -p "${HOME}/.config/browser-cli" || return 1
  cp "${LIB_DIR}/browser-cli.json" "${HOME}/.config/browser-cli/config.json" || return 1
  { echo "#!${tool_dir}/bin/python"; cat "${LIB_DIR}/page-screenshot.py"; } | sudo tee /usr/local/bin/page-screenshot >/dev/null || return 1
  { echo "#!/bin/sh"; echo "PLAYWRIGHT='${tool_dir}/bin/playwright'"; cat "${LIB_DIR}/browser-cli.sh"; } | sudo tee /usr/local/bin/browser-cli >/dev/null || return 1
  sudo chmod 755 /usr/local/bin/page-screenshot /usr/local/bin/browser-cli
}

# note: "set -e" has no effect in a function called from an "if", hence the explicit returns
install_browser() {
  # Playwright's bundled Node needs libatomic1, and can't install it for itself. only install it if it's missing,
  # because asking for it again upgrades it along with related packages
  if ! dpkg -s libatomic1 >/dev/null 2>&1; then
    sudo apt-get update -y || return 1
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y libatomic1 || return 1
  fi

  "${UV}" tool install --force "playwright==${PLAYWRIGHT_VERSION}" || return 1
  "${tool_dir}/bin/playwright" install --with-deps --only-shell chromium || return 1
}

[[ "${DOTFILES_SKIP_BROWSER:-}" == "1" ]] && skip "DOTFILES_SKIP_BROWSER=1"
command -v apt-get >/dev/null || skip "no apt-get"
sudo -n true 2>/dev/null || skip "no passwordless sudo"
[[ -x "${UV}" ]] || skip "uv not found at ${UV}"

distro="$(. /etc/os-release && echo "${ID}-${VERSION_ID:-}")"
case "${distro}" in
  debian-12 | debian-13 | ubuntu-22.04 | ubuntu-24.04 | ubuntu-26.04) ;;
  *) skip "Playwright doesn't support ${distro}" ;;
esac

tool_dir="$("${UV}" tool dir)/playwright"

if browser_works; then
  echo "browser: Playwright ${PLAYWRIGHT_VERSION} already installed"
elif ! install_browser || ! browser_works; then
  echo "warning: browser installation failed; continuing without it" >&2
  exit 0
fi

if install_commands; then
  echo "browser: ready. commands: page-screenshot, browser-cli"
else
  echo "warning: could not install the browser commands; continuing without them" >&2
fi
