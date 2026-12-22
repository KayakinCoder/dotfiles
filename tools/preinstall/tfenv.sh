TFENV_VERSION_TAG="v3.2.2"

git clone --depth=1 --branch "${TFENV_VERSION_TAG}" https://github.com/tfutils/tfenv.git ~/.tfenv

# tfenv's terraform comes before the apt one on PATH, and it downloads the latest release when a project doesn't ask
# for a version. make the version pinned in terraform.sh the default instead
terraform_version="$(dpkg-query -W -f='${Version}' terraform 2>/dev/null)"
if [[ -n "${terraform_version}" ]]; then
  echo "${terraform_version%-*}" > ~/.tfenv/version
fi

# symlink into /usr/local/bin rather than appending to ~/.bashrc: devcontainer postAttach/postCreate scripts
# run in a non-interactive shell that never reads ~/.bashrc, but /usr/local/bin is on PATH for every shell.
# this is tfenv's documented install method and its shims resolve symlinks correctly.
sudo ln -sf ~/.tfenv/bin/* /usr/local/bin/

# download the default version now, so that the first terraform command doesn't have to
if [[ -n "${terraform_version}" ]]; then
  ~/.tfenv/bin/tfenv install "${terraform_version%-*}"
fi
