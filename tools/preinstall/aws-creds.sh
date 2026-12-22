# iff aws config file doesn't exist, create it and populate with aws creds from codespaces env vars. this
# comes from a secret var in GitHub. without the var, write nothing: a blank file would block a later run
if [ -z "${AWS_E_DEV:-}" ]; then
  echo "aws-creds: AWS_E_DEV is not set; skipping ~/.aws/config"
elif ! test -f ~/.aws/config; then
  mkdir -p ~/.aws

  # these var(s) must exist in GitHub Codespaces secrets
  echo "$AWS_E_DEV" > ~/.aws/config
fi
