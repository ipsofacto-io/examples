# JVM canonical example

A Java billing service enforcing two canonical decisions with `ipso check archunit` and `ipso check semgrep`.

- [`docs/decisions/0001-domain-free-of-adapters.md`](docs/decisions/0001-domain-free-of-adapters.md) keeps `com.acme.billing.domain..` free of web and persistence adapters (`archunit`).
- [`docs/decisions/0002-sql-no-string-query.md`](docs/decisions/0002-sql-no-string-query.md) requires parameterized JDBC queries using the built-in `ipso:java/sql-no-string-query` template (`semgrep`).
- [`e2e.sh`](e2e.sh) compiles the Java sources with `javac --release 17`, verifies the compliant code passes both checks, and confirms a violating copy fails both checks.

## Passing and failing branches

- Passing branch: [`example/jvm-pass`](https://github.com/ipsofacto-io/examples/tree/example/jvm-pass)
- Failing branch: [`example/jvm-fail`](https://github.com/ipsofacto-io/examples/tree/example/jvm-fail)

Compare the two branches to see the exact diff that triggers both blocking decisions:

```bash
git diff example/jvm-pass..example/jvm-fail
```

## Run locally

With JDK 17+, `ipso`, and `semgrep` on `PATH` and `ARCHUNIT_JARS` pointing to the directory containing the pinned ArchUnit, SLF4J, and JUnit jars:

```bash
ARCHUNIT_JARS=/path/to/jars bash jvm/e2e.sh
```
