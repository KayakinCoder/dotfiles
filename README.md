My personal dotfiles, feel free to use this for Devcontainer inspiration. `install.sh` is the entrypoint; in VS Code settings, point to your dotfiles e.g.:

```json
"dotfiles.repository": "https://github.com/KayakinCoder/dotfiles",
"dotfiles.targetPath": "~/dotfiles",
"dotfiles.installCommand": "install.sh"
```

Note that GitHub Codespaces clones dotfiles to `/workspaces/.codespaces/.persistedshare/dotfiles`
