# Azure Pipelines sample

Starter pipeline and sample Terraform plan showing the `IpsoCheck@1` Azure DevOps task.

- [`azure-pipelines.yml`](azure-pipelines.yml) runs `IpsoCheck@1` against [`plans/public.json`](plans/public.json) and publishes the SARIF and verdict report artifacts.
- [`plans/public.json`](plans/public.json) intentionally violates [`docs/decisions/0001-no-public-bucket-acl.md`](../docs/decisions/0001-no-public-bucket-acl.md) so you can see the failing gate and uploaded artifacts.

See [`ipso/docs/azure-pipelines.md`](https://github.com/ipsofacto-io/ipso/blob/main/docs/azure-pipelines.md) for task inputs and extension setup details.
