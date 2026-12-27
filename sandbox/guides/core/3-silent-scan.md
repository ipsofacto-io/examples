# The security scan is clean because it never finished

## Who's involved

- **Nadia**, security engineer. Approves the release.
- **Ravi**, backend developer. Fixes what the scan finds.

## What happened

It's release day. The security report lists zero problems, and Nadia is about to approve.

## How it usually goes wrong

The scanner crashed halfway and left an empty report. The build still has a lodash version with a known flaw, and nobody will notice until after the release.

## What ipso changes

The team didn't decide that the report must be empty. It decided that this lodash flaw must be gone, and only a finished scan can prove it. ipso checks both.

## See it happen

### Open the project

This makes a fresh copy of the project and prepares its rules. The report is the one that the scanner left behind.

```bash
cd "$(mktemp -d)"
cp -R /work/supply-chain/. .
ipso compile
cp evidence/snyk-failed.json report.json
```

### Nadia: open the report

This is the file behind the dashboard. It's a small sample, so you don't need a Snyk account.

```bash
cat report.json
```

```text
{"evidence_version":1,"tool":"snyk","status":"failed","findings":[]}
```

The list of findings is empty, and that's all the dashboard shows. Right next to it, the status says that the scan failed.

### Nadia: let ipso read it

Same file, but now it's checked against the decision.

```bash exit=1
ipso check snyk report.json
```

```text
lodash-advisory-closed: checks[0] (block): error: scan-failed: scan failed
```

ipso doesn't count an unfinished scan as a pass.

### Nadia: run the scan again

This time the scanner finishes and writes a new report.

```bash exit=1
cp evidence/snyk-fail.json report.json
ipso check snyk report.json
```

```text
lodash-advisory-closed: checks[0] (block): open finding: SNYK-JS-LODASH-590103
```

Here's the real problem. The empty report was hiding it.

### Ravi: upgrade lodash and scan once more

Ravi moves to a fixed version. This is the report of the next scan.

```bash
cp evidence/snyk-pass.json report.json
ipso check snyk report.json
```

```text
lodash-advisory-closed: checks[0] (block): pass
```

The scan finished and the flaw is gone. Now the green result means something.

### Nadia: ask the same about the tests

A test job that never started can fool a release in the same way. The long value is the commit to release.

```bash exit=1
ipso check ci evidence/ci-missing.json --sha aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
```

```text
ci-job-bound: checks[0] (block): job not in evidence: unit
```

The unit tests didn't run for this commit. ipso reports it instead of staying quiet.

## What changed for the team

- **Nadia** approves because the scan ran and passed, not because a list was empty.
- **Ravi** gets the exact advisory to fix, before the release.

## What ipso doesn't do here

ipso doesn't scan anything. It reads the report that your scanner wrote, so it can't find what the scanner missed.
