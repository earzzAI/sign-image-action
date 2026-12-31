#!/usr/bin/env bash
set -euo pipefail

# Installs the Notation CLI with the AWS Signer plugin on Debian or Ubuntu.
# https://docs.aws.amazon.com/signer/latest/developerguide/image-signing-prerequisites.html

BASE_URL="https://d2hvyiie56hcat.cloudfront.net/linux"
# KEY_FINGERPRINT is the fingerprint AWS publishes for the key that signs the
# installer.
KEY_FINGERPRINT="E84AF8A2A9B52F1F4435AE71A3B52DA65461CF90"

arch="$(dpkg --print-architecture)"
package="aws-signer-notation-cli_${arch}.deb"
package_url="$BASE_URL/$arch/installer/deb/latest/$package"

work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT
cd "$work_dir"

curl -fsSL --retry 3 -O "$BASE_URL/public.key" -O "$package_url" -O "$package_url.sig"

# This keyring holds only the AWS key, so no other key can pass the check.
export GNUPGHOME="$work_dir/gnupg"
mkdir -m 700 "$GNUPGHOME"
gpg --batch --quiet --import public.key
if ! gpg --batch --status-fd 1 --verify "$package.sig" "$package" |
  grep "^\[GNUPG:\] VALIDSIG .*$KEY_FINGERPRINT" >/dev/null; then
  echo "error: $package is not signed by the AWS Signer key" >&2
  exit 1
fi

sudo dpkg -i -E "$package"

if ! notation plugin ls | grep "com.amazonaws.signer.notation.plugin" >/dev/null; then
  echo "error: Notation can't find the AWS Signer plugin" >&2
  exit 1
fi
