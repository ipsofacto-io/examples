# A discount formula that can run any code

## Who's involved

- **Ravi**, backend developer. Adds discounts to orders.
- **Nadia**, security engineer.

## What happened

The sales team wants to type discount formulas such as 'total * 0.9'. Ravi finds that eval does this in one line.

## How it usually goes wrong

eval doesn't only do math. Whoever can edit that field can run any code on the server. The change is small, the feature works, and the review is about the discount.

## What ipso changes

The team decided long ago not to use eval. ipso finds the call with Semgrep and points to the decision.

## See it happen

### Open the project

This makes a fresh copy of the project and prepares its rules.

```bash
cd "$(mktemp -d)"
cp -R /work/typescript/. .
ipso compile
```

### Ravi: add the formula

One new file in the orders service.

```bash exit=1
cat > services/orders/discount.ts <<'TS'
export function applyDiscount(total: number, formula: string): number {
  return Number(eval(formula.replace("total", String(total))));
}
TS
ipso check semgrep services
```

```text
no-eval: checks[0] (block): javascript.no-eval services/orders/discount.ts:2
```

Stopped, with the file and the line.

### Ravi: ask why

Ravi wants to know what's wrong with it before looking for another way.

```bash
ipso explain no-eval
```

```text
TypeScript and JavaScript services must not call `eval` or `new Function`.
```

The decision file also has the reason: it turns untrusted input into code.

### Ravi: do the math without eval

Sales only ever needs a percentage, so a number is enough.

```bash
cat > services/orders/discount.ts <<'TS'
export function applyDiscount(total: number, percent: number): number {
  return Math.round(total * (100 - percent) / 100);
}
TS
ipso check semgrep services
```

```text
no-eval: checks[0] (block): pass
```

Sales gets discounts and nobody gets a way into the server.

## What changed for the team

- **Nadia** doesn't have to read every pull request looking for eval.
- **Ravi** ships the feature on the same day, in a safer form.

## What ipso doesn't do here

The rule looks for eval and new Function. It doesn't find every way to run untrusted code.
