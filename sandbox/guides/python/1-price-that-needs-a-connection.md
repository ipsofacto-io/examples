# A price calculation that needs a database connection

## Who's involved

- **Ravi**, backend developer. Works on the Python shop.
- **Oskar**, staff engineer. Drew the package layout.

## What happened

Ravi needs the current stock inside the domain package and imports connect from shop.infra.

## How it usually goes wrong

The domain package holds the shop's rules and shouldn't care where data lives. After this import, nobody can use those rules without a database. The layout exists only in a diagram that Ravi has never seen.

## What ipso changes

The layout is a decision in the repository. ipso checks it with import-linter.

## See it happen

### Open the project

This makes a fresh copy of the project and prepares its rules.

```bash
cd "$(mktemp -d)"
cp -R /work/python/. .
ipso compile
```

### Ravi: add the import

One line at the end of the domain package.

```bash exit=1
echo 'from shop.infra import connect' >> shop/domain/__init__.py
ipso check importlinter .
```

```text
shop-import-boundaries: checks[0] (block): forbidden shop.domain -> shop.infra (l.4)
```

Stopped. The domain can't import the infrastructure.

### Ravi: ask why

Ravi has never heard of this rule.

```bash
ipso explain shop-import-boundaries
```

```text
`shop.api` may import `shop.domain`. `shop.domain` must not import `shop.infra`. `shop.billing` and `shop.shipping` stay independent of each other.
```

The diagram from Oskar's laptop, in words, next to the code.

### Ravi: pass the data in instead

The caller reads the stock and hands it over, so the import goes away.

```bash
sed -i '$d' shop/domain/__init__.py
ipso check importlinter .
```

```text
shop-import-boundaries: checks[0] (block): pass
```

The rules of the shop work without a database again.

## What changed for the team

- **Ravi** learns the layout from the first mistake, with the reason.
- **Oskar** has a layout that stays true, not only a diagram.

## What ipso doesn't do here

import-linter sees imports. Code that loads a module by name while it runs can get around it.
