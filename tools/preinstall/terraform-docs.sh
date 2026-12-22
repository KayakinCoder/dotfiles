# terraform-docs
TERRAFORM_DOCS_VERSION="v0.25.1"

curl -fsSL "https://github.com/terraform-docs/terraform-docs/releases/download/${TERRAFORM_DOCS_VERSION}/terraform-docs-${TERRAFORM_DOCS_VERSION}-linux-$(dpkg --print-architecture).tar.gz" \
  | sudo tar -xz --no-same-owner -C /usr/local/bin terraform-docs
