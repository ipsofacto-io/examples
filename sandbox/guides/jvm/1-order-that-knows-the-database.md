# An order that can't be tested without a database

## Who's involved

- **Emma**, payments developer. Works on the Java billing service.
- **James**, staff engineer. Designed its layers.

## What happened

Emma needs to check whether an order was already saved. The quickest way is to give the Order class its own OrderStore.

## How it usually goes wrong

Order used to be plain Java. Now every test that creates one pulls in the database code. Nobody notices one import, and a year later the tests are too slow to run before a commit.

## What ipso changes

James's decision keeps the domain classes free of web and database code. ipso checks the compiled classes with ArchUnit.

## See it happen

### Open the project

This makes a fresh copy of the project and prepares its rules.

```bash
cd "$(mktemp -d)"
cp -R /work/jvm/. .
ipso compile
```

### Emma: take the shortcut

Order gets a method that returns a store. Then we compile the service.

```bash
sed -i 's/^public class Order {/import com.acme.billing.persistence.OrderStore;\n\npublic class Order {\n    public OrderStore store() { return new OrderStore(); }\n/' src/main/java/com/acme/billing/domain/Order.java
mkdir -p target/classes
find src/main/java -name '*.java' | xargs javac --release 17 -d target/classes
head -8 src/main/java/com/acme/billing/domain/Order.java
```

```text
import com.acme.billing.persistence.OrderStore;
```

The compiler is happy.

### Emma: check the layers

ArchUnit reads the compiled classes and looks at who uses whom.

```bash exit=1
ipso check archunit target/classes --jars "$ARCHUNIT_JARS"
```

```text
domain-free-of-adapters: checks[0] (block): domain-not-to-adapters Method <com.acme.billing.domain.Order.store()> calls constructor <com.acme.billing.persistence.OrderStore.<init>()> in (Order.java:6)
domain-free-of-adapters: checks[0] (block): domain-not-to-adapters Method <com.acme.billing.domain.Order.store()> has return type <com.acme.billing.persistence.OrderStore> in (Order.java:0)
domain-free-of-adapters: checks[0] (block): layers Method <com.acme.billing.domain.Order.store()> calls constructor <com.acme.billing.persistence.OrderStore.<init>()> in (Order.java:6)
domain-free-of-adapters: checks[0] (block): layers Method <com.acme.billing.domain.Order.store()> has return type <com.acme.billing.persistence.OrderStore> in (Order.java:0)
```

Stopped. The domain depends on the persistence package, and the decision says it can't.

### Emma: keep Order plain

OrderStore already has a method that takes an Order, so Emma calls that one and undoes the change.

```bash
cp /work/jvm/src/main/java/com/acme/billing/domain/Order.java src/main/java/com/acme/billing/domain/Order.java
find src/main/java -name '*.java' | xargs javac --release 17 -d target/classes
ipso check archunit target/classes --jars "$ARCHUNIT_JARS"
```

```text
domain-free-of-adapters: checks[0] (block): pass
```

The store knows about orders. Orders don't know about the store.

## What changed for the team

- **Emma** can still test an order in milliseconds.
- **James** doesn't have to explain the layers in every review.

## What ipso doesn't do here

ArchUnit checks which classes use which. It can't tell whether the layers are a good idea.
