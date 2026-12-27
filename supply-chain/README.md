# Supply-chain example

Baselines, signed bundles, and offline evidence gates. No scanner account and no network call.

- [`docs/decisions/0001-no-public-s3-acl.md`](docs/decisions/0001-no-public-s3-acl.md) is baselined from [`plans/fail.json`](plans/fail.json), then packed into a signed bundle.
- The remaining decisions bind Checkov, Snyk, Wiz, SonarQube, Dependabot, and a CI job to local JSON evidence.
- [`e2e.sh`](e2e.sh) creates the baseline, signs a throwaway P-256 bundle, and checks both passing and failing evidence, including a failed Snyk scan.

## Run locally

You need `ipso` 0.7.0 and OpenSSL on `PATH`.

```bash
bash supply-chain/e2e.sh
```
