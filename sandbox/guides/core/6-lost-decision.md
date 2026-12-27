# Everyone remembers the decision, nobody can find it

## Who's involved

- **Oskar**, staff engineer. Remembers that the team decided this.
- **Ravi**, backend developer. Wants to share files with a partner through a public bucket.
- **Nadia**, security engineer. Would own the rule, if anyone had asked.

## What happened

In a design meeting Ravi suggests a public bucket to share files with a partner. Oskar is sure the team ruled that out last year, but can't say where it's written.

## How it usually goes wrong

It's in an old architecture decision record (ADR) that nobody has opened since. It doesn't name an owner or say where it applies, and nothing checks it. So the meeting decides again, from memory.

## What ipso changes

ipso imports the old record and shows what's missing. Once someone fills the gaps, the decision has an owner, a scope and a check.

## See it happen

### Open the project

This makes a fresh copy of the project.

```bash
cd "$(mktemp -d)"
cp -R /work/quickstart/. .
```

### Oskar: find the old record

After some searching, here it is.

```bash
cat docs/adr/0001-keep-buckets-private.md
```

```text
Artifact buckets stay private.
```

It's easy to read, but who owns it? Which repositories does it cover? Does anything check it?

### Oskar: import it

ipso adds the missing fields at the top of the file. We print just those.

```bash
ipso import docs/adr/0001-keep-buckets-private.md
head -22 docs/adr/0001-keep-buckets-private.md
```

```text
owner: team:unknown
- org: unknown
checks: []
```

ipso doesn't guess. Where the old page said nothing, it writes unknown, and Oskar can see what to ask.

### Oskar: look at a complete record

Oskar talks to Nadia's team, which owns the rule. This is the finished version, in docs/decisions.

```bash
head -20 docs/decisions/0001-no-public-s3-acl.md
```

```text
owner: team:security
criticality: blocking
ref: ipso:aws/s3-no-public-acl
```

Now it has an owner, a scope, a date for the next review and a rule that checks Terraform plans.

### Oskar: make a typo

People edit these files by hand, so mistakes happen.

```bash exit=1
sed -i 's/status: accepted/status: acepted/' docs/decisions/0001-no-public-s3-acl.md
ipso check
```

```text
docs/decisions/0001-no-public-s3-acl.md: /status: value must be one of 'proposed', 'accepted', 'verified', 'needs-review', 'rejected', 'superseded', 'deprecated'
```

ipso names the file, the field and the values it accepts. A broken decision doesn't just stop working in silence.

### Ravi: fix it, and get the answer next time

Oskar corrects the word. In the next meeting, Ravi looks it up.

```bash
sed -i 's/acepted/accepted/' docs/decisions/0001-no-public-s3-acl.md
ipso check
ipso explain no-public-s3-acl
```

```text
docs/decisions/0001-no-public-s3-acl.md: ok
title: S3 buckets have no public ACL
```

The question that restarted a debate now takes one command.

## What changed for the team

- **Oskar** is no longer the only person who remembers.
- **Ravi** gets an answer, and a team to talk to about sharing the files.
- **Nadia** is asked before the next design, not after it.

## What ipso doesn't do here

Importing doesn't fill the gaps for you. Someone still has to decide who owns the decision and how to check it.
