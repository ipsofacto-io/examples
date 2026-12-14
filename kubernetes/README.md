# Kubernetes canonical example

A Helm chart and Kustomize overlays rendered offline by `ipso render` and checked by `ipso check kyverno` and `ipso check gatekeeper`. [`ipso/docs/kubernetes.md`](https://github.com/ipsofacto-io/ipso/blob/main/docs/kubernetes.md) explains the commands.

- [`docs/decisions/0001-run-as-non-root.md`](docs/decisions/0001-run-as-non-root.md) requires `runAsNonRoot: true` on every pod (`kyverno`).
- [`docs/decisions/0002-require-owner-label.md`](docs/decisions/0002-require-owner-label.md) requires a non-empty `metadata.labels.owner` label on every workload (`opa` with `target: gatekeeper`).
- [`helm/api`](helm/api) renders a compliant pod with its defaults, a root pod with [`helm/values-root.yaml`](helm/values-root.yaml), and an unlabeled pod with [`helm/values-no-owner.yaml`](helm/values-no-owner.yaml).
- [`kustomize/overlays/prod`](kustomize/overlays/prod) is compliant, [`kustomize/overlays/root`](kustomize/overlays/root) patches the base to run as root, and [`kustomize/overlays/no-owner`](kustomize/overlays/no-owner) removes the owner label.
- [`e2e.sh`](e2e.sh) renders all six combinations and checks each verdict.

## Passing and failing branches

- Passing branch: [`example/kubernetes-pass`](https://github.com/ipsofacto-io/examples/tree/example/kubernetes-pass)
- Failing branch: [`example/kubernetes-fail`](https://github.com/ipsofacto-io/examples/tree/example/kubernetes-fail)

Compare the two branches to see the exact manifest diff that triggers both blocking decisions:

```bash
git diff example/kubernetes-pass..example/kubernetes-fail
```

## Run locally

The `kubernetes / e2e` job installs the pinned tools and runs the script whenever this directory changes:

```bash
bash kubernetes/e2e.sh
```
