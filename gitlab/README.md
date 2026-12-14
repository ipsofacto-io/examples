# GitLab CI sample

Starter configuration and sample Terraform plan showing the ipso GitLab CI/CD Catalog component.

- [`.gitlab-ci.yml`](../.gitlab-ci.yml) includes the ipso component and publishes SARIF, verdict report, and GitLab Code Quality artifacts.
- [`plans/public.json`](plans/public.json) intentionally violates [`docs/decisions/0001-no-public-bucket-acl.md`](../docs/decisions/0001-no-public-bucket-acl.md) so you can see the failing gate and uploaded reports.

See [`ipso/docs/gitlab.md`](https://github.com/ipsofacto-io/ipso/blob/main/docs/gitlab.md) for component inputs and setup details.
