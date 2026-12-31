# examples

[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/ipsofacto-io/examples/badge)](https://scorecard.dev/viewer/?uri=github.com/ipsofacto-io/examples)

Working sample projects showing [ipso](https://github.com/ipsofacto-io/ipso) engineering decisions enforced across TypeScript, JVM, Python, Terraform, Kubernetes, agent hooks, supply-chain evidence, Atlantis, multi-cloud IaC tools, and CI platforms.

Try the CLI in the browser at [play.ipsoplatform.io](https://play.ipsoplatform.io), which is not open to everyone yet. For native speed, including Kubernetes, language engines, the control plane, and Atlantis, start a local sandbox from [`sandbox/`](sandbox/).

Each canonical stack holds ten accepted decisions across TypeScript, JVM, Terraform, and Kubernetes, paired with long-lived passing and failing branches verified in GitHub Actions.

## Canonical decisions and pass/fail branches

| Stack | Decisions | Engines | Pass branch | Fail branch | Location |
| --- | --- | --- | --- | --- | --- |
| TypeScript | Service import boundaries, no `eval`, no floating promises (3) | `depcruise`, `semgrep`, `eslint` | [`example/typescript-pass`](https://github.com/ipsofacto-io/examples/tree/example/typescript-pass) | [`example/typescript-fail`](https://github.com/ipsofacto-io/examples/tree/example/typescript-fail) | [`typescript/`](typescript/) |
| JVM | Domain free of adapters, parameterized SQL queries (2) | `archunit`, `semgrep` | [`example/jvm-pass`](https://github.com/ipsofacto-io/examples/tree/example/jvm-pass) | [`example/jvm-fail`](https://github.com/ipsofacto-io/examples/tree/example/jvm-fail) | [`jvm/`](jvm/) |
| Terraform | No public S3 ACL, PostgreSQL only, approved Terraform modules (3) | `opa` (`terraform-plan`) | [`example/terraform-pass`](https://github.com/ipsofacto-io/examples/tree/example/terraform-pass) | [`example/terraform-fail`](https://github.com/ipsofacto-io/examples/tree/example/terraform-fail) | [`terraform/`](terraform/) |
| Kubernetes | Pods run as non-root, workloads carry an `owner` label (2) | `kyverno`, `opa` (`gatekeeper`) | [`example/kubernetes-pass`](https://github.com/ipsofacto-io/examples/tree/example/kubernetes-pass) | [`example/kubernetes-fail`](https://github.com/ipsofacto-io/examples/tree/example/kubernetes-fail) | [`kubernetes/`](kubernetes/) |
| Python | Shop import boundaries, no `pickle` (2) | `importlinter`, `semgrep` | not branched yet | not branched yet | [`python/`](python/) |

## Integration samples at a glance

| Sample | What it demonstrates | Verification status | Location |
| --- | --- | --- | --- |
| GitHub Actions + Terraform | `ipso check plan` via [`ipso-action`](https://github.com/ipsofacto-io/ipso-action) with SARIF and evidence upload | Runs in CI on every pull request (`ipso` v0.8.0) | [`.github/workflows/ipso.yml`](.github/workflows/ipso.yml) |
| Atlantis | Server-side Atlantis workflow that blocks `atlantis apply` on failing plans | End-to-end `atlantis / e2e` job against throwaway Gitea | [`atlantis/`](atlantis/) |
| Pulumi, CloudFormation, CDK, Bicep | Passing and failing samples for each IaC adapter family | End-to-end `adapters / e2e` job with real tools (no cloud account) | [`adapters/`](adapters/) |
| Agent hooks and MCP | Offline `ipso hook` events and a stdio `ipso mcp` client | End-to-end `agents / e2e` job | [`agents/`](agents/) |
| Baselines, bundles, and evidence | Baseline, signed bundle, and local CI or scanner evidence | End-to-end `supply-chain / e2e` job | [`supply-chain/`](supply-chain/) |
| Spacelift, env0, Scalr | Pre-apply platform hooks running `ipso check plan` | Hook commands tested in CI (`platforms / hooks`); Scalr verified live, Spacelift and env0 not yet run on vendor platforms | [`platforms/`](platforms/) |
| Azure Pipelines | Copy-pasteable pipeline using `IpsoCheck@1` | Exit code and artifacts verified by `ci / azure-pipelines` in [`ipso`](https://github.com/ipsofacto-io/ipso); not yet run on Azure DevOps | [`azure/`](azure/) |
| GitLab CI | Copy-pasteable pipeline using the ipso CI/CD Catalog component | Exit code and artifacts verified by `ci / gitlab` in [`ipso`](https://github.com/ipsofacto-io/ipso); not yet run on GitLab | [`gitlab/`](gitlab/) |

## TypeScript

[`typescript/`](typescript/) enforces service import boundaries with `depcruise`, bans `eval` and `new Function` with `semgrep`, and catches unawaited Promises with type-aware `eslint`. The `typescript / e2e` CI job runs the pinned tools whenever `typescript/` changes.

## JVM

[`jvm/`](jvm/) compiles a Java 17 billing service and enforces domain-to-adapter isolation with `archunit` and parameterized JDBC queries with `semgrep`. The `jvm / e2e` CI job runs the pinned tools whenever `jvm/` changes.

## Terraform

[`terraform/`](terraform/) enforces three blocking decisions (`no-public-s3-acl`, `postgres-only`, and `approved-terraform-modules`) against Terraform plan JSON fixtures using built-in templates and a custom Rego policy. The `terraform / e2e` CI job runs whenever `terraform/` changes.

At the repository root, [`.github/workflows/ipso.yml`](.github/workflows/ipso.yml) also runs `ipso check plan` via `ipso-action` against [`terraform/plan.json`](terraform/plan.json) on every pull request, uploading SARIF to GitHub Code Scanning and retaining the verdict report as an artifact:

- [`docs/decisions/0001-no-public-bucket-acl.md`](docs/decisions/0001-no-public-bucket-acl.md) is a **blocking** decision that the root plan satisfies.
- [`docs/decisions/0002-encrypted-ebs-volumes.md`](docs/decisions/0002-encrypted-ebs-volumes.md) is a **warning** decision that the root plan intentionally breaks so you can see the alert in this repository's Security tab.

## Python

[`python/`](python/) enforces shop import boundaries with `import-linter` and bans `pickle` with `semgrep`. The `python / e2e` CI job runs the pinned tools whenever `python/` changes.

## Agent hooks and MCP

[`agents/`](agents/) compiles an `agent-edit` decision, feeds documented hook events to `ipso hook`, and drives `ipso mcp` over stdio. The `agents / e2e` CI job runs whenever `agents/` changes.

## Baselines, bundles, and evidence

[`supply-chain/`](supply-chain/) creates a baseline from a failing plan, packs and signs a bundle with a throwaway P-256 key, and evaluates local CI, Checkov, Snyk, Wiz, SonarQube, and Dependabot evidence. The `supply-chain / e2e` CI job runs whenever `supply-chain/` changes.

## Kubernetes (Helm and Kustomize)

[`kubernetes/`](kubernetes/) renders a Helm chart and Kustomize overlays offline with `ipso render`, then evaluates the rendered manifests with `ipso check kyverno` (non-root pods) and `ipso check gatekeeper` (required `owner` label). The `kubernetes / e2e` CI job runs the pinned tools whenever `kubernetes/` changes.

## Atlantis

[`atlantis/`](atlantis/) runs a real Atlantis server against a local Gitea instance using a custom workflow that adds `ipso check plan` to the plan stage.

- A plan that breaks a **blocking** decision fails the plan step and deletes the plan file so `atlantis apply` has nothing to apply.
- A plan with only a **warning** applies normally.

The `atlantis / e2e` CI job proves both paths whenever `atlantis/` changes.

## Pulumi, CloudFormation, CDK, and Bicep

[`adapters/`](adapters/) contains one decision per IaC adapter family, paired with a passing sample and a failing sample for each tool. The `adapters / e2e` CI job runs the real CLI tools offline (no cloud account required) whenever `adapters/` changes.

## Spacelift, env0, and Scalr

[`platforms/`](platforms/) provides a pre-apply hook for each Terraform platform.

- The `platforms / hooks` CI job runs the exact hook commands against real Terraform plans and asserts their exit codes.
- The Scalr hook has been verified live on Scalr; Spacelift and env0 have not yet been tested on their hosted platforms.

## Azure Pipelines

[`azure/`](azure/) contains [`azure/azure-pipelines.yml`](azure/azure-pipelines.yml), a starter pipeline to copy once the ipso Azure DevOps extension is installed.

- `IpsoCheck@1` evaluates [`azure/plans/public.json`](azure/plans/public.json), which intentionally violates [`docs/decisions/0001-no-public-bucket-acl.md`](docs/decisions/0001-no-public-bucket-acl.md) and fails the job.
- `PublishPipelineArtifact@1` still uploads the SARIF file and verdict report for inspection.
- Extension publishing is manual; this pipeline has not been run on Azure DevOps yet, though its exit code and output files are verified by `ci / azure-pipelines` in [`ipsofacto-io/ipso`](https://github.com/ipsofacto-io/ipso).

## GitLab CI

[`gitlab/`](gitlab/) pairs [`.gitlab-ci.yml`](.gitlab-ci.yml) with [`gitlab/plans/public.json`](gitlab/plans/public.json) as a starter pipeline to copy once the ipso component is published to the GitLab CI/CD Catalog.

- The included component runs `ipso check plan` on [`gitlab/plans/public.json`](gitlab/plans/public.json), which intentionally violates [`docs/decisions/0001-no-public-bucket-acl.md`](docs/decisions/0001-no-public-bucket-acl.md) and fails the job.
- Even on failure, the job publishes the SARIF file, the verdict report, and a GitLab Code Quality report.
- Catalog publishing is manual; this pipeline has not been run on GitLab yet, though its exit code and output files are verified by `ci / gitlab` in [`ipsofacto-io/ipso`](https://github.com/ipsofacto-io/ipso).

## Local sandboxes

[`sandbox/`](sandbox/) builds modular images for the core and Kubernetes tools, TypeScript, JVM, Python, and live IaC synthesis. Each one tells short stories about a team at an online shop: who is involved, what goes wrong, and what ipso does about it. Start with `bash sandbox/launch.sh core`, or read the stories in [`sandbox/README.md`](sandbox/README.md). The control-plane sandbox lives in [`ipso-server`](https://github.com/ipsofacto-io/ipso-server) under `deploy/sandbox`.

## License

Apache License, Version 2.0. See [LICENSE](LICENSE).

Copyright 2026 Luca Bertelli.

## Trademarks

The ipso name and logo are not licensed under this repository's license. The [trademark and conformance policy](https://github.com/ipsofacto-io/.github/blob/main/TRADEMARKS.md) says how to use them and when software may be called EDR conformant.

## Docs deploy

After every check started on a `main` commit has passed, `.github/workflows/docs-dispatch.yml` starts the docs deploy on `ipsofacto-io/ipso` and passes that commit. The deploy checks this repository out at the vetted commit and publishes only if the docs checks pass. The `docs-dispatch` environment accepts deployments from `main` only and holds `IPSO_DOCS_DISPATCH_TOKEN`, a fine-grained token that can start Actions on `ipsofacto-io/ipso` and cannot write repository contents.

## Contributing

Follow the contributor guidelines in [ipsofacto-io/.github](https://github.com/ipsofacto-io/.github/blob/main/CONTRIBUTING.md). All commits require a `Signed-off-by` trailer (`git commit -s`).
