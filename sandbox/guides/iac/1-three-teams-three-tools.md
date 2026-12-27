# Three teams, three infrastructure tools, one reviewer

## Who's involved

- **Ines**, platform engineer. Reviews infrastructure for all three teams.
- **Mei**, payments developer. Uses Pulumi.
- **Ravi**, backend developer. Uses the AWS CDK. A third team uses Bicep.

## What happened

The shop's teams picked different tools: Pulumi, the AWS CDK and Bicep. Ines reviews the changes of all three.

## How it usually goes wrong

Each tool has its own format and its own way to write rules. Ines keeps three setups up to date by hand, and the one that falls behind is the one that misses something.

## What ipso changes

The decisions live in one folder, whatever tool they're for. ipso reads what each tool produces and reports the result in the same way.

## See it happen

### Open the project

This makes a fresh copy of the project and prepares its rules.

```bash
cd "$(mktemp -d)"
cp -R /work/adapters/. .
ipso compile
```

### Mei: preview a short password with Pulumi

Mei's program generates a database password with 8 characters. Pulumi previews it without creating anything. The first preview may download a plugin.

```bash exit=1
export PULUMI_BACKEND_URL=file:///tmp PULUMI_CONFIG_PASSPHRASE=throwaway
pulumi stack select --create dev --cwd pulumi/fail --non-interactive
pulumi preview --json --cwd pulumi/fail --non-interactive > password.json
ipso check pulumi password.json
```

```text
long-generated-passwords: checks[0] (block): urn:pulumi:dev::adapters-fail::random:index/randomPassword:RandomPassword::databasePassword: generated passwords have at least 16 characters
```

The decision asks for 16 characters. ipso caught it in the preview.

### Ravi: make the log bucket public with the AWS CDK

Ravi's app can make the bucket public with one setting. The CDK turns the app into a CloudFormation template, and ipso reads that.

```bash exit=1
(cd cdk && npx --no-install cdk synth --quiet --context public=true --output ../logs)
ipso check cloudformation logs/AdaptersSample.template.json
```

```text
no-public-buckets: checks[0] (block): Logs6819BB44: S3 buckets have no public ACL
```

Same form of result: decision, resource, reason.

### Ines: check the third team's storage account, written in Bicep

Bicep builds an ARM template. The storage account is inside a module, where it's easy to overlook.

```bash exit=1
bicep build bicep/fail.bicep --outfile storage.json
ipso check arm storage.json
```

```text
no-public-blobs: checks[0] (block): Microsoft.Storage/storageAccounts/ipsosamplepublic: storage accounts refuse public blob access
```

Another cloud, and Ines reads the result in the same way.

### Ravi: fix the bucket

Without the setting, the bucket is private.

```bash
(cd cdk && npx --no-install cdk synth --quiet --output ../logs)
ipso check cloudformation logs/AdaptersSample.template.json
```

```text
no-public-buckets: checks[0] (block): pass
```

One fixed, two to go. The Pulumi and Bicep versions that pass are in pulumi/pass and bicep/pass.bicep.

## What changed for the team

- **Ines** keeps one folder of decisions and reads one kind of result.
- **Mei** keeps Pulumi.
- **Ravi** keeps the CDK.

## What ipso doesn't do here

ipso checks the files that the tools produce, not the running cloud. Each format still needs a rule that understands it.
