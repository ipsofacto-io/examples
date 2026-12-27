# Ravi's plan breaks three rules that Ravi has never seen

## Who's involved

- **Ravi**, backend developer. Needs a database and a bucket for the orders service.
- **Ines**, platform engineer. Reviews every infrastructure change, for every team.

## What happened

Ravi joined last month and needs a database and a storage bucket for the orders service. An older project has something close, so Ravi copies its Terraform, changes the names and gets ready to open a pull request.

## How it usually goes wrong

The copy brings along a public bucket, a MySQL database and a network module from an unknown GitHub account. The team decided against all three long ago, but nobody told Ravi. Either Ines spots them in review, or nobody does.

## What ipso changes

The three decisions are files in the same repository. ipso checks the plan against them and names each one it breaks, before anyone reviews it.

## See it happen

### Open the project

This makes a fresh copy of the project, with Ravi's plan in it.

```bash
cd "$(mktemp -d)"
cp -R /work/terraform/. .
cp plans/fail.json plan.json
```

### Ravi: look at the plan

These are the lines that matter: where the network module comes from, who can read the bucket, and which database gets created.

```bash
grep -nE '"source"|"acl"|"engine"' plan.json
```

```text
7:          "source": "github.com/untrusted-org/terraform-aws-vpc",
34:          "acl": "public-read"
47:          "engine": "mysql",
```

None of this is a syntax error, so nothing warns Ravi.

### Ines: turn the decisions into rules

The security and platform teams wrote each decision as a Markdown file in docs/decisions. This command prepares the rule behind each file.

```bash
ipso compile
```

```text
docs/decisions/0001-no-public-s3-acl.md: checks[0] (opa): compiled 2 artifacts
docs/decisions/0002-postgres-only.md: checks[0] (opa): compiled 2 artifacts
docs/decisions/0003-approved-terraform-modules.md: checks[0] (opa): compiled 1 artifact
```

Three files, three decisions, ready to check a plan. You run this again only when a decision changes.

### Ravi: check the plan before asking for a review

Ravi runs the check locally. CI can run the same command on the pull request.

```bash exit=1
ipso check plan plan.json
```

```text
no-public-s3-acl: checks[0] (block): aws_s3_bucket.artifacts: aws_s3_bucket_acl.artifacts acl must not be public-read
postgres-only: checks[0] (block): aws_db_instance.orders: aws_db_instance.orders engine must be postgres
approved-terraform-modules: checks[0] (block): module.network: module.network uses unapproved module source "github.com/untrusted-org/terraform-aws-vpc"
```

Three problems, one per line. Each line starts with the name of the decision, then says which resource breaks it and how.

### Ravi: ask why

MySQL worked fine at Ravi's last job. Why not here?

```bash
ipso explain postgres-only
```

```text
title: New relational datastores use PostgreSQL
path: docs/decisions/0002-postgres-only.md
```

The answer is the decision itself, and the file to open. The file also gives the reason (every extra database engine adds backups, upgrades and on-call work) and the team to ask.

### Ravi: fix the three lines and check again

In real life Ravi edits the Terraform code and plans again. This machine has no Terraform, so we edit the plan directly.

```bash
sed -i 's/public-read/private/; s/mysql/postgres/' plan.json
sed -i 's#github.com/untrusted-org/terraform-aws-vpc#registry.terraform.io/ipsofacto-io/vpc/aws#' plan.json
ipso check plan plan.json
```

```text
no-public-s3-acl: checks[0] (block): pass
postgres-only: checks[0] (block): pass
approved-terraform-modules: checks[0] (block): pass
```

All three pass. Ravi opens the pull request now.

## What changed for the team

- **Ravi** learned three team rules, with the reasons, before anyone had to point them out.
- **Ines** reviews the design instead of hunting for public buckets.

## What ipso doesn't do here

ipso reads the plan, not your cloud account. It won't see a bucket that someone makes public by hand. And a failed check blocks a merge only if your repository requires that check.
