#!/usr/bin/env bash
set -euo pipefail

arch="${TARGETARCH:-$(uname -m)}"
case "$arch" in
  amd64 | x86_64)
    pulumi_arch=x64
    pulumi_sum=ec08f86671fd58f0a186540e1cee00066393beaf5c6716b0075f690919800432
    bicep_arch=x64
    bicep_sum=b09ec25a9d376c1f8e33ede6ed22b587f915ad68488d5db77a6f9541748c7f6e
    ;;
  arm64 | aarch64)
    pulumi_arch=arm64
    pulumi_sum=c2e1b600b37d9d84551259b6f391f5035e336dfe63c49412f22d855a91995ed5
    bicep_arch=arm64
    bicep_sum=9cbf6a211137e894a863fbc842e355c2197fc2124a7bda902afe1bceffa35245
    ;;
  *)
    echo "no IaC tools for ${arch}" >&2
    exit 1
    ;;
esac

tmp="$(mktemp -d)"
curl -fsSL -o "${tmp}/pulumi.tar.gz" "https://github.com/pulumi/pulumi/releases/download/v3.273.0/pulumi-v3.273.0-linux-${pulumi_arch}.tar.gz"
echo "${pulumi_sum}  ${tmp}/pulumi.tar.gz" | sha256sum -c -
tar -xzf "${tmp}/pulumi.tar.gz" -C "$tmp"
cp "${tmp}"/pulumi/* /usr/local/bin/
curl -fsSL -o /usr/local/bin/bicep "https://github.com/Azure/bicep/releases/download/v0.48.1/bicep-linux-${bicep_arch}"
echo "${bicep_sum}  /usr/local/bin/bicep" | sha256sum -c -
chmod 0755 /usr/local/bin/bicep /usr/local/bin/pulumi
rm -rf "$tmp"
