#!/usr/bin/env bash
# Copies two different test images into the local registry, and signs only one of them.
# Needs Docker (with buildx) and cosign (see "Install the CLIs" in the README).
#
#   scripts/sign-image.sh
#
# The cosign key pair goes to .cosign/ (git-ignored). The first run creates it, and the public
# key is written into the policy, so the policy always trusts the key you sign with.
set -euo pipefail
cd "$(dirname "$0")/.."

# One registry, two names: the cluster uses the first, this script (on the host) the second.
# Signatures are stored next to the image by digest, so Kyverno finds them under either name.
REGISTRY=kyverno-sandbox-registry.localhost:5000
REGISTRY_FROM_HOST=localhost:5112
# Pinned by digest, so everyone gets the same images, even if the upstream tags move.
SIGNED_SOURCE=nginxinc/nginx-unprivileged:1.27@sha256:f9dfa9c20b2b0b7c5cc830374f22f23dee3f750b6c5291ca7e0330b5c88e6403
# A different image: signatures belong to a digest, so the same image under another tag would
# count as signed too.
UNSIGNED_SOURCE=nginxinc/nginx-unprivileged:1.27-alpine@sha256:65e3e85dbaed8ba248841d9d58a899b6197106c23cb0ff1a132b7bfe0547e4c0
export COSIGN_PASSWORD="" # the key has no password: this is a sandbox

mkdir -p .cosign
if [[ ! -f .cosign/cosign.key ]]; then
  echo "Creating a cosign key pair in .cosign/"
  (cd .cosign && cosign generate-key-pair)
fi

if [[ ! -f .cosign/signing-config.json ]]; then
  # An empty signing config: sign with the key only, and don't publish anything to the public
  # Sigstore services (Rekor transparency log, timestamp authority). Fine for a local test.
  cosign signing-config create --out .cosign/signing-config.json
fi

# Registry to registry, without pulling the image locally; the digest stays the same.
docker buildx imagetools create --tag "$REGISTRY_FROM_HOST/web:signed" "$SIGNED_SOURCE"
docker buildx imagetools create --tag "$REGISTRY_FROM_HOST/web:unsigned" "$UNSIGNED_SOURCE"

# Sign by digest, so the signature covers exactly this image content, not a tag that can move.
DIGEST=$(docker buildx imagetools inspect "$REGISTRY_FROM_HOST/web:signed" --format '{{.Manifest.Digest}}')
cosign sign --key .cosign/cosign.key --signing-config .cosign/signing-config.json \
  --allow-insecure-registry --yes "$REGISTRY_FROM_HOST/web@$DIGEST"

echo
echo "Signed   $REGISTRY/web:signed ($DIGEST)"
echo "Unsigned $REGISTRY/web:unsigned"
# Put the public key into the policy, replacing the key block that's there.
POLICY=policies/verify-images/require-signed-images.yaml
awk -v keyfile=.cosign/cosign.pub '
  /-----BEGIN PUBLIC KEY-----/ {
    indent = substr($0, 1, index($0, "-") - 1)
    while ((getline line < keyfile) > 0) print indent line
    skip = 1; next
  }
  skip && /-----END PUBLIC KEY-----/ { skip = 0; next }
  !skip
' "$POLICY" > "$POLICY.tmp" && mv "$POLICY.tmp" "$POLICY"

echo
echo "Public key written to $POLICY (apply it again if it changed):"
cat .cosign/cosign.pub
