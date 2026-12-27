# Core and Kubernetes sandbox

This image already has `ipso` 0.7.0, Helm 4.3.1, Kustomize 5.8.3, Kyverno 1.19.2, and Gator 3.23.1. Nothing here needs a cloud account.

## 01 Quickstart

```bash
cd /work/quickstart
ipso check
ipso compile
ipso explain no-public-s3-acl
cp -R /work/quickstart /tmp/quickstart-import
cd /tmp/quickstart-import
ipso import docs/adr/0001-keep-buckets-private.md
```

Break it: change `status: accepted` to `status: nonsense` in the decision file, then run `ipso check`. The command exits 1. Restore `accepted` to return to green.

## 02 Terraform plans

```bash
cd /work/terraform
bash e2e.sh
```

The script checks a compliant plan, then a plan with a public ACL, MySQL, and an unapproved module.

## 03 Offline IaC adapters

```bash
cd /work/adapters
ipso check
ipso compile
ipso check cloudformation cloudformation/pass.yaml
sed 's/AccessControl: Private/AccessControl: PublicRead/' cloudformation/pass.yaml > /tmp/cfn-fail.yaml
ipso check cloudformation /tmp/cfn-fail.yaml
```

The first check passes. The rewritten template fails. Live Pulumi, CDK, and Bicep synthesis live in the `iac` image.

## 04 Baselines and bundles

```bash
cd /work/supply-chain
bash e2e.sh
```

The script records a baseline, signs a throwaway P-256 bundle, and evaluates local evidence.

## 05 Evidence gates

The same `supply-chain/e2e.sh` run covers CI, Checkov, Snyk, Wiz, SonarQube, and Dependabot fixtures, including a failed Snyk scan.

## 06 Agent guardrails

```bash
cd /work/agents
bash e2e.sh
```

The script generates rules files, feeds documented hook events to `ipso hook`, and drives `ipso mcp` over stdio.

## 07 Kubernetes offline

```bash
cd /work/kubernetes
bash e2e.sh
```

The script renders Helm and Kustomize, then checks Kyverno and Gatekeeper on passing and failing manifests.
