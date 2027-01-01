# everything below is also saved to this log, so that problems can be found after the container is created. the braces
# and pipe, rather than bash's "exec > >(tee)", are because this file may be run by plain sh
{
echo "dotfiles: install started $(date -u)"

# first things first, pip is needed by some downstream tools
sudo DEBIAN_FRONTEND=noninteractive apt-get update -y
sudo apt-get install pipx python3-pip -y

# install all scripts located here. note that /tools/extra are other tools I've used in the past but don't currently
# use regularly enough to preinstall
for script in ./tools/preinstall/*.sh; do
  echo "dotfiles: running $script"
  /bin/bash "$script" || echo "dotfiles: WARNING: $script exited with an error"
done

# note that codespaces does not, as their docs *somewhat* misleadingly allude to, do this for you:
cp -r ./.config/* ~/.config/
cp .bash_aliases ~/.bash_aliases

# my aws home
echo 'export AWS_DEFAULT_REGION=us-west-2' >> ~/.bashrc

# claude settings
mkdir -p ~/.claude
cp tools/lib/claude-settings.json ~/.claude/settings.json
cp tools/lib/claude-keybindings.json ~/.claude/keybindings.json
cp tools/lib/claude-statusline-command.sh ~/.claude/statusline-command.sh
mkdir -p ~/.claude/hooks
cp tools/lib/claude-hooks/block-destructive.sh ~/.claude/hooks/block-destructive.sh
chmod +x ~/.claude/hooks/block-destructive.sh
cp tools/lib/CLAUDE.md ~/.claude/CLAUDE.md
mkdir -p ~/.claude/skills
cp -r tools/lib/claude-skills/* ~/.claude/skills/

echo "dotfiles: install finished $(date -u)"
} 2>&1 | tee ~/.dotfiles-install.log
