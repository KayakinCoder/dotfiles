---
name: headless-browser
description: Look at a local web page rendered in headless Chromium, using the page-screenshot and browser-cli commands. Use after creating or changing a web page, or to click through, test or debug one in a browser.
---

# Headless Browser

Most of my dev containers have headless Chromium, installed by my dotfiles (`~/dotfiles/tools/preinstall/playwright.sh`, from https://github.com/KayakinCoder/dotfiles).

Only open local pages: HTML files on disk, or a dev server on `localhost`. The full rule is in `~/.claude/CLAUDE.md`.

## Commands

Use the browser through two custom commands that the same script puts in `/usr/local/bin`. They aren't standard tools, so use `--help` rather than searching for documentation online:

- `page-screenshot <file or localhost URL> -o /tmp/shot.png` takes one screenshot and prints browser errors; then read the image. Options include `--width`, `--full-page`, `--dark` and `--click <selector>`.
- `browser-cli` is a wrapper around Playwright's own `playwright cli`, configured for these containers. It keeps a browser open for multi-step work: `open`, `snapshot` (lists element refs), `click <ref>`, `fill`, `screenshot`, `console`, `close`. Local files need a full `file://` URL. Run `browser-cli --help` for the rest, and `close` when finished.

## If the Commands Are Missing or Not Working

Read the install script to see how they were set up, then tell me what you found. Don't install a browser yourself.
