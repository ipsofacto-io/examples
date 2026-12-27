#!/usr/bin/env bash
set -euo pipefail

arch="${TARGETARCH:-$(uname -m)}"
case "$arch" in
  amd64 | x86_64)
    archive=ipso_0.8.0_linux_amd64.tar.gz
    sum=8f89c3228949193f33cc82865d1db9a99e5fc6a858adcc51284e13736fe0ae85
    ;;
  arm64 | aarch64)
    archive=ipso_0.8.0_linux_arm64.tar.gz
    sum=1c0baac65ad547218ecefcbfeef20dc9f7f8766426983f60b1374eac89012139
    ;;
  *)
    echo "no ipso release for ${arch}" >&2
    exit 1
    ;;
esac

tmp="$(mktemp -d)"
curl -fsSL -o "${tmp}/${archive}" "https://github.com/ipsofacto-io/ipso/releases/download/v0.8.0/${archive}"
echo "${sum}  ${tmp}/${archive}" | sha256sum -c -
tar -xzf "${tmp}/${archive}" -C /usr/local/bin ipso
chmod 0755 /usr/local/bin/ipso
rm -rf "$tmp"
ipso --version
