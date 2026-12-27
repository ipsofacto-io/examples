#!/usr/bin/env bash
set -euo pipefail

# Before the scripts below, which write into the sample projects that the stories copy.
story --check

cd /work/quickstart
ipso check
ipso compile
ipso explain no-public-s3-acl | grep -q no-public-s3-acl
tmp="$(mktemp -d)"
cp -R /work/quickstart/. "$tmp/"
ipso import "${tmp}/docs/adr/0001-keep-buckets-private.md"
grep -q '^edr: 1' "${tmp}/docs/adr/0001-keep-buckets-private.md"

bash /work/terraform/e2e.sh
bash /work/kubernetes/e2e.sh
bash /work/agents/e2e.sh
bash /work/supply-chain/e2e.sh

cd /work/adapters
ipso check
ipso compile
ipso check cloudformation cloudformation/pass.yaml
sed 's/AccessControl: Private/AccessControl: PublicRead/' cloudformation/pass.yaml > "${tmp}/cfn-fail.yaml"
if ipso check cloudformation "${tmp}/cfn-fail.yaml"; then
  echo "FAIL: public CloudFormation ACL passed" >&2
  exit 1
fi

echo "PASS: core sandbox scenarios"
