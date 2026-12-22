#!/usr/bin/env bash
#
# Installs a pinned AWS CLI v2, replacing any other version.
#
# AWS names its Linux builds x86_64 and aarch64, which matches `uname -m`:
#   aarch64: containers on an Apple chip Mac or Windows on Snapdragon
#   x86_64:  Codespaces, and containers on Intel or AMD machines
#
set -uo pipefail

AWS_CLI_VERSION="2.44.0"

main() {
  set -e

  local workdir
  workdir="$(mktemp -d -t aws-cli-install.XXXXXXXXXX)"
  trap "rm -rf '${workdir}'" EXIT

  curl -fsSL -o "${workdir}/awscliv2.zip" "https://awscli.amazonaws.com/awscli-exe-linux-$(uname -m)-${AWS_CLI_VERSION}.zip"
  unzip -q "${workdir}/awscliv2.zip" -d "${workdir}"
  sudo "${workdir}/aws/install" --update

  aws --version
}

# run in a subshell, not in an `if`, because bash ignores `set -e` inside an `if` condition
(main)
if [ $? -ne 0 ]; then
  echo "warning: AWS CLI installation failed, continuing without it" >&2
fi
exit 0
