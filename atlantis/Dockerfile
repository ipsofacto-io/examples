# The Atlantis image plus a verified ipso release.
FROM ghcr.io/runatlantis/atlantis:v0.49.0@sha256:389f1c1bf12bd08d647f0383b13cd531e5667a6c654adadf4932d6bf4d5e0c13

ARG TARGETARCH

USER root
RUN set -eu; \
    version=0.8.0; \
    case "${TARGETARCH}" in \
      amd64) checksum=8f89c3228949193f33cc82865d1db9a99e5fc6a858adcc51284e13736fe0ae85 ;; \
      arm64) checksum=1c0baac65ad547218ecefcbfeef20dc9f7f8766426983f60b1374eac89012139 ;; \
      *) echo "no ipso release for ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    archive="ipso_${version}_linux_${TARGETARCH}.tar.gz"; \
    wget -q -O "/tmp/${archive}" "https://github.com/ipsofacto-io/ipso/releases/download/v${version}/${archive}"; \
    echo "${checksum}  /tmp/${archive}" | sha256sum -c -; \
    tar -xzf "/tmp/${archive}" -C /usr/local/bin ipso; \
    rm "/tmp/${archive}"
USER atlantis
