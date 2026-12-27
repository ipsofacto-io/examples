# The payment that nobody waited for

## Who's involved

- **Mei**, payments developer. Gets the support tickets.
- **Ravi**, backend developer. Changed one line.

## What happened

Ravi tidies up the orders service and drops an await by accident. The tests pass, because in the tests the payment always succeeds.

## How it usually goes wrong

In production a payment fails now and then. The order is confirmed anyway, because the code never waited for the answer. Mei hears about it from customers.

## What ipso changes

The team decided that every Promise must be awaited, returned or caught. ipso runs ESLint with type information to find the ones that aren't.

## See it happen

### Open the project

This makes a fresh copy of the project and prepares its rules.

```bash
cd "$(mktemp -d)"
cp -R /work/typescript/. .
ipso compile
```

### Ravi: drop the await

This is the whole change.

```bash
sed -i 's/await chargeOrder/chargeOrder/' services/orders/index.ts
grep -n 'chargeOrder(' services/orders/index.ts
```

```text
6:  chargeOrder(orderId, totalCents);
```

One missing word. It's easy to miss in review.

### Ravi: check the code

ESLint reads the types, so it knows that chargeOrder returns a Promise.

```bash exit=1
ipso check eslint services
```

```text
no-floating-promises: checks[0] (block): @typescript-eslint/no-floating-promises services/orders/index.ts:6:3: Promises must be awaited, end with a call to .catch, end with a call to .then with a rejection handler or be explicitly marked as ignored with the `void` operator.
```

Stopped, with the file and the line.

### Ravi: put it back

The order waits for the payment again.

```bash
sed -i 's/  chargeOrder(/  await chargeOrder(/' services/orders/index.ts
ipso check eslint services
```

```text
no-floating-promises: checks[0] (block): pass
```

A failed payment now fails the order, where the code can handle it.

## What changed for the team

- **Mei** gets no more tickets about orders that were never paid.
- **Ravi** finds the missing word before the merge.

## What ipso doesn't do here

The check makes sure that the code waits for the payment. What it does when the payment fails is still up to Ravi.
