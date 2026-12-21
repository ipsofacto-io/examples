# Local sandboxes

Self-contained images for trying ipso without a third-party SaaS account. Each family image already holds `ipso` and the engines for that family. The browser playground at [play.ipsoplatform.io](https://play.ipsoplatform.io) covers the CLI-only scenarios once that host is published.

```bash
bash sandbox/launch.sh core
bash sandbox/launch.sh typescript
bash sandbox/launch.sh jvm
bash sandbox/launch.sh python
bash sandbox/launch.sh iac
bash sandbox/launch.sh atlantis
```

`launch.sh` builds the image if needed and opens a shell. The entrypoint prints a break-and-fix guide, then leaves a free shell. Pass a command to skip the guide:

```bash
docker compose -f sandbox/compose.yaml --profile core run --rm core bash /opt/ipso-sandbox/smoke.sh
```

Atlantis mode starts Gitea on `http://127.0.0.1:3000` and Atlantis on `http://127.0.0.1:4141`, prints throwaway credentials, and leaves two pull requests ready: one blocked by a blocking decision, and one that only warns. Stop it with:

```bash
docker compose -p ipso-sandbox-atlantis -f atlantis/compose.yaml --profile atlantis down --volumes
```

The core sandbox also opens from [`.devcontainer/devcontainer.json`](../.devcontainer/devcontainer.json).

Images are built locally. Publishing them to GHCR needs a separate approval.
