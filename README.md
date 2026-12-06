# dotfiles

My personal dotfiles, feel free to use this for Devcontainer inspiration. `install.sh` is the entrypoint; in VS Code settings, point to your dotfiles:

```json
"dotfiles.repository": "https://github.com/KayakinCoder/dotfiles",
"dotfiles.targetPath": "~/dotfiles",
"dotfiles.installCommand": "install.sh"
```

## Claude Plugins

Claude plugins are installed but disabled by default, primarily because each skill consumes a lot of context. See [tools/preinstall/claude.sh](tools/preinstall/claude.sh) for a list of installed plugins; explicitly enable those you'd like to use:

```
claude plugin enable aws-core@claude-plugins-official --scope user
```
