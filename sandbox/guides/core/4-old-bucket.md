# A good new rule blocks everyone on its first day

## Who's involved

- **Nadia**, security engineer. Wants no public buckets, starting today.
- **Ravi**, backend developer. Has an unrelated change to merge.
- **Ines**, platform engineer. Will clean up the old bucket when there's time.

## What happened

Nadia's team decides that no storage bucket may be public, and turns the check on.

## How it usually goes wrong

One bucket has been public for years and another team depends on it. Now every pull request fails, even the ones that never touch storage. By lunch someone asks to switch the check off, and the rule is gone.

## What ipso changes

ipso can record the problems that were already there. Those are set aside and still counted. Anything new fails.

## See it happen

### Open the project

This makes a fresh copy of the project and prepares its rules. It also writes two plans: today's, and one from a week later.

```bash
cd "$(mktemp -d)"
cp -R /work/supply-chain/. .
ipso compile
cp plans/fail.json plan.json
jq '.resource_changes += (.resource_changes[0:2] | tostring | gsub("artifacts"; "exports") | fromjson)' plan.json > next-plan.json
```

### Ravi: open an unrelated pull request

Ravi didn't change any bucket. The plan still contains the old one.

```bash exit=1
ipso check plan plan.json
```

```text
no-public-s3-acl: checks[0] (block): aws_s3_bucket.artifacts: aws_s3_bucket_acl.artifacts acl must not be public-read
```

The rule is right, and it still blocks the wrong person.

### Nadia: record what was already there

Nadia creates a baseline: a list of the problems that existed before the rule.

```bash
ipso baseline create plan plan.json
ipso compile
```

```text
no-public-s3-acl: checks[0]: recorded 1
wrote .ipso/baseline.json, run ipso compile to apply it
```

One old problem is on the list. The list is a file in Git, so the team can review any change to it.

### Ravi: check the same plan again

Nothing in the plan has changed.

```bash
ipso check plan plan.json
```

```text
no-public-s3-acl: checks[0] (block): waived (baseline: 1)
```

Ravi can merge. The old bucket isn't forgotten: every result still counts it.

### Ravi: add a new public bucket by mistake

A week later Ravi adds a bucket for exports and leaves it public.

```bash exit=1
ipso check plan next-plan.json
```

```text
no-public-s3-acl: checks[0] (block): aws_s3_bucket.exports: aws_s3_bucket_acl.exports acl must not be public-read
no-public-s3-acl: checks[0] (block): baselined: 1
```

The old bucket is still set aside. The new one is stopped.

### Ines: clean up and shorten the list

Ines makes both buckets private, then updates the baseline.

```bash
sed -i 's/public-read/private/' next-plan.json
ipso check plan next-plan.json
ipso baseline update plan next-plan.json
```

```text
no-public-s3-acl: checks[0] (block): pass
no-public-s3-acl: checks[0]: removed 1, kept 0
```

The list is empty. Updating only ever removes entries, so the old problem can't slip back in.

## What changed for the team

- **Nadia** has the rule in force from the first day.
- **Ravi** isn't blocked by a bucket that belongs to someone else.
- **Ines** knows exactly how much is left to clean up.

## What ipso doesn't do here

A baseline doesn't make the old bucket safe. It stays public until someone fixes it.
