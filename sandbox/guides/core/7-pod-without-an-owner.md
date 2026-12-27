# A pod crashes at night and nobody knows whose it is

## Who's involved

- **Ines**, platform engineer. On call this week.
- **Ravi**, backend developer. Deploys the API with Helm.

## What happened

It's 3 a.m. and a pod called ipso-api keeps restarting. Ines is on call and needs to reach the team behind it.

## How it usually goes wrong

The chart can add the owner as a label, but someone left the value empty. Ines wakes up two wrong people before finding Ravi. The same week, a security review finds that another copy of the pod runs as root, because of one line in a values file.

## What ipso changes

The team decides that every pod names its owner and never runs as root. ipso renders the chart the way Helm would and checks the result, before anything reaches the cluster.

## See it happen

### Open the project

This makes a fresh copy of the project and prepares its rules.

```bash
cd "$(mktemp -d)"
cp -R /work/kubernetes/. .
ipso compile
```

### Ravi: render the chart with the values for this deploy

ipso calls Helm and writes plain Kubernetes manifests. No cluster is involved.

```bash
ipso render helm helm/api --values helm/values-no-owner.yaml --out rendered/no-owner
cat rendered/no-owner/manifests.yaml
```

```text
kind: Pod
name: ipso-api
```

No owner anywhere: the chart leaves the label out when the value is empty. Kubernetes doesn't mind.

### Ravi: check who owns it

This decision is checked by Gatekeeper's own test tool, gator.

```bash exit=1
ipso check gatekeeper rendered/no-owner
```

```text
require-owner-label: checks[0] (block): Pod/ipso-api: missing required owner label
```

Stopped. The pod can't be deployed without the name of a team.

### Ravi: check how it runs

Another values file, for debugging, lets the container run as root. Kyverno checks this one.

```bash exit=1
ipso render helm helm/api --values helm/values-root.yaml --out rendered/root
ipso check kyverno rendered/root
```

```text
run-as-non-root: checks[0] (block): default/Pod/ipso-api: runAsNonRoot must be true
```

Stopped again, by a different engine. The result has the same form: decision, resource, reason.

### Ravi: use the default values

The chart's own defaults name the owner and don't run as root.

```bash
ipso render helm helm/api --out rendered/good
ipso check gatekeeper rendered/good
ipso check kyverno rendered/good
```

```text
require-owner-label: checks[0] (block): pass
run-as-non-root: checks[0] (block): pass
```

Both pass. This is what goes to the cluster.

## What changed for the team

- **Ines** finds the right team from the label, at any hour.
- **Ravi** learns about the empty label from a check, not from a call at night.

## What ipso doesn't do here

ipso checks the manifests, not the cluster. If someone changes a pod with kubectl, you need an admission controller to stop it.
