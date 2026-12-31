# The search box that can read the whole database

## Who's involved

- **Emma**, payments developer. Adds a lookup by order number.
- **Sarah**, security engineer.

## What happened

Emma writes a query and adds the order number to the end of the SQL text. It works with every order number Emma tries.

## How it usually goes wrong

Someone types a quote and some SQL into the search box instead of a number, and the database runs it. That's SQL injection, and one string with a plus sign is enough.

## What ipso changes

The decision says that queries use placeholders. ipso finds the ones that don't with Semgrep.

## See it happen

### Open the project

This makes a fresh copy of the project and prepares its rules.

```bash
cd "$(mktemp -d)"
cp -R /work/jvm/. .
ipso compile
```

### Emma: build the query from text

The placeholder is replaced by the order number itself.

```bash
sed -i 's/connection.prepareStatement("SELECT 1 FROM orders WHERE id = ?")/connection.prepareStatement("SELECT 1 FROM orders WHERE id = " + order.id())/; /stmt.setString/d' src/main/java/com/acme/billing/persistence/OrderStore.java
grep -n prepareStatement src/main/java/com/acme/billing/persistence/OrderStore.java
```

```text
11:        try (PreparedStatement stmt = connection.prepareStatement("SELECT 1 FROM orders WHERE id = " + order.id())) {
```

Shorter than before, and it works.

### Emma: check the code

Semgrep looks at how the query text is built.

```bash exit=1
ipso check semgrep src
```

```text
sql-no-string-query: checks[0] (block): java.sql-no-string-query src/main/java/com/acme/billing/persistence/OrderStore.java:11
```

Stopped, with the file and the line.

### Emma: use the placeholder

Emma goes back to the version with the question mark.

```bash
cp /work/jvm/src/main/java/com/acme/billing/persistence/OrderStore.java src/main/java/com/acme/billing/persistence/OrderStore.java
ipso check semgrep src
```

```text
sql-no-string-query: checks[0] (block): pass
```

Whatever someone types, the database treats it as a value, not as SQL.

## What changed for the team

- **Sarah** knows that every query in this service gets the same check.
- **Emma** gets the fix before the code leaves the laptop.

## What ipso doesn't do here

The rule covers queries made with JDBC. Another database library needs its own rule.
