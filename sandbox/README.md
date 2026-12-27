# Local sandboxes

Each sandbox is a container with `ipso`, the tools it works with, and a few short stories. A story starts with a problem that a team runs into at work. It shows who is involved, how it usually goes wrong, and what changes with ipso. You run every command yourself. Nothing needs a cloud account.

## Start

You need Docker with Compose, or Podman with Compose.

```bash
bash sandbox/launch.sh core
```

The first start builds the image, which takes a few minutes. Then you get the list of stories. Type `story 1` for the first one and press Enter to run each step.

If you prefer to read first, open a story from the tables below. The commands and their results are all there.

## The people

The stories happen at a small online shop.

- **Ravi**, backend developer. Has a deadline and wants the change to go out.
- **Mei**, payments developer. Owns the billing service.
- **Ines**, platform engineer. Reviews the infrastructure and is on call when it breaks.
- **Nadia**, security engineer. Owns the rules that nobody may skip.
- **Oskar**, staff engineer. Made most of the decisions that others have to follow.
- **A coding agent**, which writes code for Ravi and Mei and doesn't know what the team decided.

## The stories

### Infrastructure, agents and Kubernetes

`bash sandbox/launch.sh core`

| Story | What ipso does |
| --- | --- |
| [Ravi's plan breaks three rules that Ravi has never seen](guides/core/1-risky-plan.md) | Checks a Terraform plan and names the three decisions it breaks, before anyone reviews it. |
| [A coding agent is about to lose the shop's cents](guides/core/2-agent-money.md) | Gives the decision to a coding agent, and stops the edit that ignores it. |
| [The security scan is clean because it never finished](guides/core/3-silent-scan.md) | Tells a finished security scan from one that crashed and reported nothing. |
| [A good new rule blocks everyone on its first day](guides/core/4-old-bucket.md) | Sets aside the problems you already had and stops only the new ones. |
| [The pull request that fixes the build by changing the rules](guides/core/5-changed-rules.md) | Checks with the rules that security signed, not the ones edited on the branch. |
| [Everyone remembers the decision, nobody can find it](guides/core/6-lost-decision.md) | Turns an old decision record into one with an owner, a scope and a check. |
| [A pod crashes at night and nobody knows whose it is](guides/core/7-pod-without-an-owner.md) | Checks a Helm chart with Gatekeeper and Kyverno before it reaches the cluster. |

### TypeScript

`bash sandbox/launch.sh typescript`

| Story | What ipso does |
| --- | --- |
| [Orders reaches into Billing's private code](guides/typescript/1-private-import.md) | Finds an import that reaches into another team's internal files. |
| [A discount formula that can run any code](guides/typescript/2-eval-discount.md) | Finds a call to `eval` and says why the team doesn't use it. |
| [The payment that nobody waited for](guides/typescript/3-payment-nobody-waited-for.md) | Finds the missing `await` that would confirm an unpaid order. |

### Java

`bash sandbox/launch.sh jvm`

| Story | What ipso does |
| --- | --- |
| [An order that can't be tested without a database](guides/jvm/1-order-that-knows-the-database.md) | Finds a domain class that depends on the database code. |
| [The search box that can read the whole database](guides/jvm/2-query-made-of-strings.md) | Finds an SQL query that is open to injection. |

### Python

`bash sandbox/launch.sh python`

| Story | What ipso does |
| --- | --- |
| [A price calculation that needs a database connection](guides/python/1-price-that-needs-a-connection.md) | Finds an import that breaks the package layout, and explains the layout. |
| [A cache file that can take over the server](guides/python/2-cache-that-runs-code.md) | Finds data loaded with `pickle`, which can run code. |

### Pulumi, AWS CDK and Bicep

`bash sandbox/launch.sh iac`

| Story | What ipso does |
| --- | --- |
| [Three teams, three infrastructure tools, one reviewer](guides/iac/1-three-teams-three-tools.md) | Checks the output of all three tools and reports it in one form. |

### Pull requests with Atlantis

`bash sandbox/launch.sh atlantis`

Ines applies Terraform from pull requests with Atlantis. Ravi wants to test a service from home and opens its endpoint to the internet. The pull request has one changed line and a harmless title, and Ines has ten others to read.

This sandbox starts a real Atlantis and a small Git server on your machine, with two pull requests from Ravi:

1. **Open the endpoint.** The team decided that endpoints stay private, so the plan fails. The comment from Atlantis names the resource and the reason. If someone writes `atlantis apply`, there's no plan to apply.
2. **Keep the endpoint private.** The plan passes, with a warning that the endpoint has no owner. The team decided that a missing owner shouldn't stop a change, so `atlantis apply` works.

The script prints the addresses, a throwaway password and the command that stops everything.

## Use your own commands

The shell stays open after a story, and the sample projects are under `/work`. Each story works on its own copy, so you can break things and start again.

- `story` shows the list again.
- `story --check` runs every story and checks that the results are still the ones on the page. CI does the same.

After you update this repository, build the image again to get the new stories:

```bash
docker compose -f sandbox/compose.yaml --profile core build core
```

The core sandbox also opens from [`.devcontainer/devcontainer.json`](../.devcontainer/devcontainer.json). Type `story` in its terminal to start.

You can also try seven stories in the browser at [play.ipsoplatform.io](https://play.ipsoplatform.io), which is not open to everyone yet. The images here are built on your machine and aren't published.

## Change a story

A story is a Markdown file in [`guides/`](guides/). A `bash` block holds the commands of one step, and `exit=1` after `bash` says that the last command should fail with that code. The `text` block after it holds lines that the output must contain. Run the smoke script of the image to check a change:

```bash
docker compose -f sandbox/compose.yaml --profile core build core
docker compose -f sandbox/compose.yaml --profile core run --rm core bash /opt/ipso-sandbox/smoke.sh
```
