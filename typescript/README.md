# TypeScript canonical example

A multi-service TypeScript sample enforcing three canonical decisions with `ipso check depcruise`, `ipso check semgrep`, and `ipso check eslint`.

- [`docs/decisions/0001-service-import-boundaries.md`](docs/decisions/0001-service-import-boundaries.md) blocks any service from importing another service's `internal/` directory (`depcruise`).
- [`docs/decisions/0002-no-eval.md`](docs/decisions/0002-no-eval.md) blocks `eval` and `new Function` using the built-in `ipso:javascript/no-eval` template (`semgrep`).
- [`docs/decisions/0003-no-floating-promises.md`](docs/decisions/0003-no-floating-promises.md) blocks unawaited Promises with type-aware `@typescript-eslint/no-floating-promises` (`eslint`).
- [`e2e.sh`](e2e.sh) checks the compliant `services/` tree and then runs all three checks against a temporary violating copy.

## Passing and failing branches

- Passing branch: [`example/typescript-pass`](https://github.com/ipsofacto-io/examples/tree/example/typescript-pass)
- Failing branch: [`example/typescript-fail`](https://github.com/ipsofacto-io/examples/tree/example/typescript-fail)

Compare the two branches to see the exact diff that triggers all three blocking decisions:

```bash
git diff example/typescript-pass..example/typescript-fail
```

## Run locally

With the pinned `ipso`, `dependency-cruiser`, `semgrep`, and `eslint` releases on `PATH`:

```bash
bash typescript/e2e.sh
```
