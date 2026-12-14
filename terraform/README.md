# Terraform canonical example

Terraform plan fixtures enforcing three canonical OPA/Rego decisions with `ipso check plan`.

- [`docs/decisions/0001-no-public-s3-acl.md`](docs/decisions/0001-no-public-s3-acl.md) blocks public S3 bucket ACLs using the built-in `ipso:aws/s3-no-public-acl` template.
- [`docs/decisions/0002-postgres-only.md`](docs/decisions/0002-postgres-only.md) requires new relational datastores to use PostgreSQL using the built-in `ipso:terraform/postgres-only` template.
- [`docs/decisions/0003-approved-terraform-modules.md`](docs/decisions/0003-approved-terraform-modules.md) restricts module calls to approved sources using the custom Rego policy [`policies/approved-modules.rego`](policies/approved-modules.rego).
- [`plans/pass.json`](plans/pass.json) satisfies all three decisions, [`plans/fail.json`](plans/fail.json) breaks all three, and [`plans/current.json`](plans/current.json) holds the active plan checked on the pass and fail branches.
- [`plan.json`](plan.json) is the repository-root plan checked by [`.github/workflows/ipso.yml`](../.github/workflows/ipso.yml) via `ipso-action`.

## Passing and failing branches

- Passing branch: [`example/terraform-pass`](https://github.com/ipsofacto-io/examples/tree/example/terraform-pass)
- Failing branch: [`example/terraform-fail`](https://github.com/ipsofacto-io/examples/tree/example/terraform-fail)

Compare the two branches to see the exact plan diff that triggers all three blocking decisions:

```bash
git diff example/terraform-pass..example/terraform-fail
```

## Run locally

With `ipso` on `PATH`:

```bash
bash terraform/e2e.sh
```
