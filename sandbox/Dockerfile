# syntax=docker/dockerfile:1.7

FROM debian:bookworm-slim@sha256:8fc23199a66929a35c183c2592c022cd5a99f07fd512fc0e1b9cee4b7329fe2c AS core-k8s
ARG TARGETARCH
RUN apt-get update \
 && apt-get install -y --no-install-recommends bash ca-certificates curl git jq openssl passwd python3 tar gzip \
 && rm -rf /var/lib/apt/lists/*
COPY sandbox/install-ipso.sh sandbox/install-k8s.sh /tmp/
RUN bash /tmp/install-ipso.sh && bash /tmp/install-k8s.sh && rm /tmp/install-ipso.sh /tmp/install-k8s.sh
COPY sandbox/quickstart /work/quickstart
COPY terraform /work/terraform
COPY kubernetes /work/kubernetes
COPY adapters /work/adapters
COPY agents /work/agents
COPY supply-chain /work/supply-chain
COPY sandbox/guides/core /opt/ipso-sandbox/stories
COPY sandbox/smoke/core.sh /opt/ipso-sandbox/smoke.sh
COPY sandbox/entrypoint.sh /usr/local/bin/ipso-sandbox
COPY sandbox/story.sh /usr/local/bin/story
RUN chmod 0755 /usr/local/bin/ipso-sandbox /usr/local/bin/story /opt/ipso-sandbox/smoke.sh
WORKDIR /work
RUN if ! id -u 1000 >/dev/null 2>&1; then useradd --create-home --uid 1000 --shell /bin/bash sandbox; fi \
 && chown -R 1000:1000 /work
USER 1000
ENTRYPOINT ["ipso-sandbox"]

FROM node:26-bookworm-slim@sha256:91800df00693b328158b9ed5ed77eb28d63afdba500fed37789eed57dc17e214 AS typescript
ARG TARGETARCH
RUN apt-get update \
 && apt-get install -y --no-install-recommends bash ca-certificates curl git jq openssl passwd python3 python3-pip python3-venv tar gzip \
 && rm -rf /var/lib/apt/lists/*
COPY sandbox/install-ipso.sh sandbox/install-semgrep.sh sandbox/install-node-tools.sh /tmp/
COPY .github/tools/semgrep/requirements.txt /tmp/semgrep-requirements.txt
COPY .github/tools/depcruise /tmp/depcruise
COPY .github/tools/eslint /tmp/eslint
RUN bash /tmp/install-ipso.sh && bash /tmp/install-semgrep.sh && bash /tmp/install-node-tools.sh \
 && rm -rf /tmp/install-ipso.sh /tmp/install-semgrep.sh /tmp/install-node-tools.sh /tmp/semgrep-requirements.txt /tmp/depcruise /tmp/eslint
ENV PATH="/opt/eslint/node_modules/.bin:/opt/semgrep/bin:${PATH}"
COPY typescript /work/typescript
COPY sandbox/guides/typescript /opt/ipso-sandbox/stories
COPY sandbox/smoke/typescript.sh /opt/ipso-sandbox/smoke.sh
COPY sandbox/entrypoint.sh /usr/local/bin/ipso-sandbox
COPY sandbox/story.sh /usr/local/bin/story
RUN chmod 0755 /usr/local/bin/ipso-sandbox /usr/local/bin/story /opt/ipso-sandbox/smoke.sh
WORKDIR /work/typescript
RUN if ! id -u 1000 >/dev/null 2>&1; then useradd --create-home --uid 1000 --shell /bin/bash sandbox; fi \
 && chown -R 1000:1000 /work /opt/eslint
USER 1000
ENTRYPOINT ["ipso-sandbox"]

FROM eclipse-temurin:21-jdk-noble@sha256:94b1944cddd1829ecf6adec6f7b0dd9eb8727320d91309cf053ee9429baf5630 AS jvm
ARG TARGETARCH
RUN apt-get update \
 && apt-get install -y --no-install-recommends bash ca-certificates curl git jq openssl passwd python3 python3-pip python3-venv tar gzip \
 && rm -rf /var/lib/apt/lists/*
COPY sandbox/install-ipso.sh sandbox/install-semgrep.sh sandbox/install-archunit.sh /tmp/
COPY .github/tools/semgrep/requirements.txt /tmp/semgrep-requirements.txt
COPY .github/tools/archunit/jars.lock /tmp/jars.lock
RUN bash /tmp/install-ipso.sh && bash /tmp/install-semgrep.sh && bash /tmp/install-archunit.sh \
 && rm -rf /tmp/install-ipso.sh /tmp/install-semgrep.sh /tmp/install-archunit.sh /tmp/semgrep-requirements.txt /tmp/jars.lock
ENV PATH="/opt/semgrep/bin:${PATH}"
ENV ARCHUNIT_JARS=/opt/archunit-jars
COPY jvm /work/jvm
COPY sandbox/guides/jvm /opt/ipso-sandbox/stories
COPY sandbox/smoke/jvm.sh /opt/ipso-sandbox/smoke.sh
COPY sandbox/entrypoint.sh /usr/local/bin/ipso-sandbox
COPY sandbox/story.sh /usr/local/bin/story
RUN chmod 0755 /usr/local/bin/ipso-sandbox /usr/local/bin/story /opt/ipso-sandbox/smoke.sh
WORKDIR /work/jvm
RUN if ! id -u 1000 >/dev/null 2>&1; then useradd --create-home --uid 1000 --shell /bin/bash sandbox; fi \
 && chown -R 1000:1000 /work
USER 1000
ENTRYPOINT ["ipso-sandbox"]

FROM python:3.13-slim-bookworm@sha256:e7eb637a371cde6969075753238611dfda78dc9eeea4b5790708ebf4f1addee7 AS python
ARG TARGETARCH
RUN apt-get update \
 && apt-get install -y --no-install-recommends bash ca-certificates curl git jq openssl passwd python3-venv tar gzip \
 && rm -rf /var/lib/apt/lists/*
COPY sandbox/install-ipso.sh sandbox/install-semgrep.sh sandbox/install-python-tools.sh /tmp/
COPY .github/tools/semgrep/requirements.txt /tmp/semgrep-requirements.txt
COPY .github/tools/importlinter/requirements.txt /tmp/importlinter-requirements.txt
RUN bash /tmp/install-ipso.sh && bash /tmp/install-semgrep.sh && bash /tmp/install-python-tools.sh \
 && rm -rf /tmp/install-ipso.sh /tmp/install-semgrep.sh /tmp/install-python-tools.sh /tmp/semgrep-requirements.txt /tmp/importlinter-requirements.txt
ENV PATH="/opt/importlinter/bin:/opt/semgrep/bin:${PATH}"
COPY python /work/python
COPY sandbox/guides/python /opt/ipso-sandbox/stories
COPY sandbox/smoke/python.sh /opt/ipso-sandbox/smoke.sh
COPY sandbox/entrypoint.sh /usr/local/bin/ipso-sandbox
COPY sandbox/story.sh /usr/local/bin/story
RUN chmod 0755 /usr/local/bin/ipso-sandbox /usr/local/bin/story /opt/ipso-sandbox/smoke.sh
WORKDIR /work/python
RUN if ! id -u 1000 >/dev/null 2>&1; then useradd --create-home --uid 1000 --shell /bin/bash sandbox; fi \
 && chown -R 1000:1000 /work
USER 1000
ENTRYPOINT ["ipso-sandbox"]

FROM node:26-bookworm-slim@sha256:91800df00693b328158b9ed5ed77eb28d63afdba500fed37789eed57dc17e214 AS iac-adapters
ARG TARGETARCH
RUN apt-get update \
 && apt-get install -y --no-install-recommends bash ca-certificates curl git jq openssl passwd tar gzip libicu72 \
 && rm -rf /var/lib/apt/lists/*
COPY sandbox/install-ipso.sh sandbox/install-iac.sh /tmp/
RUN bash /tmp/install-ipso.sh && bash /tmp/install-iac.sh && rm /tmp/install-ipso.sh /tmp/install-iac.sh
COPY adapters /work/adapters
RUN npm ci --ignore-scripts --prefix /work/adapters/cdk
COPY sandbox/guides/iac /opt/ipso-sandbox/stories
COPY sandbox/smoke/iac.sh /opt/ipso-sandbox/smoke.sh
COPY sandbox/entrypoint.sh /usr/local/bin/ipso-sandbox
COPY sandbox/story.sh /usr/local/bin/story
RUN chmod 0755 /usr/local/bin/ipso-sandbox /usr/local/bin/story /opt/ipso-sandbox/smoke.sh
WORKDIR /work/adapters
RUN if ! id -u 1000 >/dev/null 2>&1; then useradd --create-home --uid 1000 --shell /bin/bash sandbox; fi \
 && chown -R 1000:1000 /work
USER 1000
ENTRYPOINT ["ipso-sandbox"]
