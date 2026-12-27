# Orders reaches into Billing's private code

## Who's involved

- **Ravi**, backend developer. Works on the orders service.
- **Mei**, payments developer. Owns the billing service.

## What happened

Ravi needs to record a payment. The editor suggests recordEntry from Billing's internal folder. It does exactly what Ravi needs, so Ravi imports it.

## How it usually goes wrong

Next month Mei moves the ledger to a new file. Nothing outside Billing should notice, but Orders stops building. Mei didn't know that anyone used that file.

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

### Ravi: accept the editor's suggestion

This adds the import at the top of the orders service.

```bash
sed -i '1i import { recordEntry } from "../billing/internal/ledger";' services/orders/index.ts
head -3 services/orders/index.ts
```

```text
import { recordEntry } from "../billing/internal/ledger";
```

It compiles and it works. Nothing in TypeScript objects to it.

### Ravi: check the imports

ipso runs dependency-cruiser with the team's rule.

```bash exit=1
ipso check depcruise services
```

```text
service-import-boundaries: checks[0] (block): no-cross-service-internal-imports services/orders/index.ts -> services/billing/internal/ledger.ts
```

Stopped. The line names the file that imports and the file it shouldn't reach.

### Ravi: go through the front door

Billing's public function, chargeOrder, was already imported. Ravi removes the shortcut.

```bash
sed -i 1d services/orders/index.ts
ipso check depcruise services
```

```text
service-import-boundaries: checks[0] (block): pass
```

Orders now depends only on what Billing promises to keep.

## What changed for the team

- **Mei** can move the ledger without breaking another team.
- **Ravi** finds out in seconds, not when the build breaks next month.

## What ipso doesn't do here

The check sees the import. It can't tell whether chargeOrder does what Ravi expects.
