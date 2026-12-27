# Python canonical example

A shop package enforcing two canonical decisions with `ipso check importlinter` and `ipso check semgrep`.

- [`docs/decisions/0001-shop-import-boundaries.md`](docs/decisions/0001-shop-import-boundaries.md) keeps `shop.api` above `shop.domain`, keeps `shop.domain` free of `shop.infra`, and keeps `shop.billing` independent of `shop.shipping` (`importlinter`).
- [`docs/decisions/0002-no-pickle.md`](docs/decisions/0002-no-pickle.md) bans `pickle` deserialization with the built-in `ipso:python/no-pickle` template (`semgrep`).
- [`e2e.sh`](e2e.sh) verifies the compliant packages pass both checks and that a violating copy fails both checks.

## Run locally

You need `ipso` 0.7.0, a `python` on `PATH` with import-linter 2.15 and grimp 3.18, and Semgrep 1.182.1.

```bash
bash python/e2e.sh
```
