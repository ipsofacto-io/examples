#!/usr/bin/env bash
set -euo pipefail

arch="${TARGETARCH:-$(uname -m)}"
case "$arch" in
  amd64 | x86_64)
    helm_arch=amd64
    helm_sum=0403a88ae20913d11b10a2467b50087721fea7581736da6b9d3992f5357fe54b
    kustomize_arch=amd64
    kustomize_sum=cb9e31198d3f63b44848bd0afc4c8efc56e6cfef9c93a4a39a211940e6decd61
    kyverno_arch=x86_64
    kyverno_sum=357eaf1df8bc24ddd5a73979fadeaae6a032e8710f11af264229756e4956bf4a
    gator_arch=amd64
    gator_sum=c268d7b809c9fe59a110ab0bf7c296ab00b0b6c894c209cd15e94194590291bb
    ;;
  arm64 | aarch64)
    helm_arch=arm64
    helm_sum=8cf8f66ecbc252ac8f7f06cca68aba88508ddfde3a6a34feb1678ad1694b4f88
    kustomize_arch=arm64
    kustomize_sum=9867b76482cfc6d25b546abc1d2b5a32bd137505aba640649b4b378f64f6d68f
    kyverno_arch=arm64
    kyverno_sum=250f2a02f143d5c6425e686b13c130d3a3ba7372dba6a7210d599d1b0dd12e92
    gator_arch=arm64
    gator_sum=2d4bd0e28e708c2893a66fdca652f1d775b23fc5a3c07571fd314ba06d19ff2b
    ;;
  *)
    echo "no Kubernetes tools for ${arch}" >&2
    exit 1
    ;;
esac

install_archive() {
  local url="$1" sum="$2" inside="$3" dest="$4" tmp
  tmp="$(mktemp -d)"
  curl -fsSL -o "${tmp}/archive.tar.gz" "$url"
  echo "${sum}  ${tmp}/archive.tar.gz" | sha256sum -c -
  tar -xzf "${tmp}/archive.tar.gz" -C "$tmp"
  install -m 0755 "${tmp}/${inside}" "$dest"
  rm -rf "$tmp"
}

install_archive "https://get.helm.sh/helm-v4.3.1-linux-${helm_arch}.tar.gz" "$helm_sum" "linux-${helm_arch}/helm" /usr/local/bin/helm
install_archive "https://github.com/kubernetes-sigs/kustomize/releases/download/kustomize%2Fv5.8.3/kustomize_v5.8.3_linux_${kustomize_arch}.tar.gz" "$kustomize_sum" kustomize /usr/local/bin/kustomize
install_archive "https://github.com/kyverno/kyverno/releases/download/v1.19.2/kyverno-cli_v1.19.2_linux_${kyverno_arch}.tar.gz" "$kyverno_sum" kyverno /usr/local/bin/kyverno
install_archive "https://github.com/open-policy-agent/gatekeeper/releases/download/v3.23.1/gator-v3.23.1-linux-${gator_arch}.tar.gz" "$gator_sum" gator /usr/local/bin/gator
