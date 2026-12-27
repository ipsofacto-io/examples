# The pull request that fixes the build by changing the rules

## Who's involved

- **Ravi**, backend developer. Asked an agent to "make CI pass" before a deadline.
- **Coding agent**, an AI assistant that writes code. Found the quickest way to do it.
- **Nadia**, security engineer. Owns the rules.

## What happened

Ravi's plan fails three checks and a deadline is close. Ravi asks a coding agent to make CI pass. The rules are files in the same repository, so the agent edits the rules.

## How it usually goes wrong

The pull request touches forty files. In review, three small edits to decision files are easy to miss. The build is green, and a public bucket goes live.

## What ipso changes

Nadia's team signs the approved rules. CI checks the plan with the signed copy, whatever the branch says.

## See it happen

### Open the project

This makes a fresh copy of the project and prepares its rules. It also creates a throwaway key pair for Nadia's team.

```bash
cd "$(mktemp -d)"
cp -R /work/terraform/. .
ipso compile
cp plans/fail.json plan.json
mkdir -p /tmp/nadia
openssl genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -out /tmp/nadia/private.pem
openssl pkey -in /tmp/nadia/private.pem -pubout -out public.pem
```

### Nadia: sign the approved rules

Nadia packs the rules into a bundle and signs it with a key that only the security team has.

```bash
ipso bundle pack --layout bundle
ipso bundle sign --layout bundle --key /tmp/nadia/private.pem > bundle.digest
```

```text
sha256:
```

That long value is a fingerprint of the rules. If a rule changes, the fingerprint changes too.

### Coding agent: make CI pass the easy way

The agent leaves the plan alone and turns every blocking decision into a warning.

```bash
sed -i 's/criticality: blocking/criticality: warning/' docs/decisions/*.md
ipso compile
ipso check plan plan.json
```

```text
no-public-s3-acl: checks[0] (warn): aws_s3_bucket.artifacts: aws_s3_bucket_acl.artifacts acl must not be public-read
postgres-only: checks[0] (warn): aws_db_instance.orders: aws_db_instance.orders engine must be postgres
approved-terraform-modules: checks[0] (warn): module.network: module.network uses unapproved module source "github.com/untrusted-org/terraform-aws-vpc"
```

The same three problems, but now they only warn. The command succeeds, and the build would be green.

### CI: check with the signed rules instead

CI gets the fingerprint and the public key from its own settings, so the branch can't change them. Here they're files next to the plan.

```bash exit=1
ipso check plan plan.json --bundle bundle --digest $(cat bundle.digest) --key public.pem
```

```text
no-public-s3-acl: checks[0] (block): aws_s3_bucket.artifacts: aws_s3_bucket_acl.artifacts acl must not be public-read
postgres-only: checks[0] (block): aws_db_instance.orders: aws_db_instance.orders engine must be postgres
approved-terraform-modules: checks[0] (block): module.network: module.network uses unapproved module source "github.com/untrusted-org/terraform-aws-vpc"
```

The edits on the branch make no difference. The plan is stopped by the rules that Nadia signed.

### Ravi: fix the plan, not the rules

Ravi corrects the three lines and CI runs again.

```bash
sed -i 's/public-read/private/; s/mysql/postgres/' plan.json
sed -i 's#github.com/untrusted-org/terraform-aws-vpc#registry.terraform.io/ipsofacto-io/vpc/aws#' plan.json
ipso check plan plan.json --bundle bundle --digest $(cat bundle.digest) --key public.pem
```

```text
no-public-s3-acl: checks[0] (block): pass
postgres-only: checks[0] (block): pass
approved-terraform-modules: checks[0] (block): pass
```

Green for the right reason.

## What changed for the team

- **Nadia** knows that CI uses only the rules the security team signed.
- **Ravi** finds out before the release that the shortcut didn't fix anything.

## What ipso doesn't do here

The signature protects the rules, not the CI job that runs them. If a branch can edit that job, protect its file too.
