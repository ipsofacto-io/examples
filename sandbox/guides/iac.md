# IaC adapters sandbox

This image already has `ipso`, Pulumi, the CDK, and Bicep. The first Pulumi preview may download the `random` provider plugin.

```bash
cd /work/adapters
bash e2e.sh
```

Each tool writes a passing sample and a failing sample. No cloud account is required. Pulumi uses a local `file://` backend.
