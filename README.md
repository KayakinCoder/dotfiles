# dotfiles

My personal dotfiles, feel free to use this for Devcontainer inspiration. 

**Setup**

- Install the VS Code [Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) extension
- Dev > Containers > Copy Git Config
  - Enable this so that your ~/.gitconfig is copied into the container. Without it, you'll need to initialize your git settings from scratch.
- Edit VS Code settings.json using the example below
  - Interestingly, Dev Containers extension marks its `dotfiles.*` settings as `"scope": "machine"`. The result being that VS Code does not sync these settings across machines, so you'll need add this to your settings JSON on all of your workstations

```json
"dotfiles.repository": "https://github.com/KayakinCoder/dotfiles",
"dotfiles.targetPath": "~/dotfiles",
"dotfiles.installCommand": "install.sh"
```

## Claude Plugins

Claude plugins are installed *but disabled by default*, primarily because each skill consumes a lot of context. See [tools/preinstall/claude.sh](tools/preinstall/claude.sh) for a list of installed plugins; explicitly enable those you'd like to use:

```
claude plugin enable aws-core@claude-plugins-official --scope user
```
