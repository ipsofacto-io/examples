# Orders reaches into Billing's private code

## Who's involved

- **Tom**, backend developer. Works on the orders service.
- **Emma**, payments developer. Owns the billing service.

## What happened

Tom needs to record a payment. The editor suggests recordEntry from Billing's internal folder. It does exactly what Tom needs, so Tom imports it.

## How it usually goes wrong

Next month Emma moves the ledger to a new file. Nothing outside Billing should notice, but Orders stops building. Emma didn't know that anyone used that file.

## What ipso changes

The decision says that services talk to each other through their public entry point. ipso checks every import, whoever or whatever wrote it.

## See it happen

### Open the project

This makes a fresh copy of the project and prepares its rules.

```bash
cd "$(mktemp -d)"
cp -R /work/typescript/. .
ipso compile
```

### Tom: accept the editor's suggestion

This adds the import at the top of the orders service.

```bash
sed -i '1i import { recordEntry } from "../billing/internal/ledger";' services/orders/index.ts
head -3 services/orders/index.ts
```

```text
import { recordEntry } from "../billing/internal/ledger";
```

It compiles and it works. Nothing in TypeScript objects to it.

### Tom: check the imports

ipso runs dependency-cruiser with the team's rule.

```bash exit=1
ipso check depcruise services
```

```text
service-import-boundaries: checks[0] (block): no-cross-service-internal-imports services/orders/index.ts -> services/billing/internal/ledger.ts
```

Stopped. The line names the file that imports and the file it shouldn't reach.

### Tom: go through the front door

Billing's public function, chargeOrder, was already imported. Tom removes the shortcut.

```bash
sed -i 1d services/orders/index.ts
ipso check depcruise services
```

```text
service-import-boundaries: checks[0] (block): pass
```

Orders now depends only on what Billing promises to keep.

## What changed for the team

- **Emma** can move the ledger without breaking another team.
- **Tom** finds out in seconds, not when the build breaks next month.

## What ipso doesn't do here

The check sees the import. It can't tell whether chargeOrder does what Tom expects.
