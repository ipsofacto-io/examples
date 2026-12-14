---
edr: 1
id: 01M9TVA5XGX9HV7QPPAD9ANGTR
slug: domain-free-of-adapters
title: "Domain classes do not depend on web or persistence adapters"
status: accepted
owner: team:platform
scope:
  - org: ipsofacto-io
    repo: "ipsofacto-io/examples"
valid_from: 2026-12-14
valid_to: null
review_by: 2027-12-14
supersedes: []
criticality: blocking
checks:
  - engine: archunit
    ref: rules/archunit.json
waivers: []
sources:
  - type: spec
    url: https://github.com/ipsofacto-io/examples/tree/main/jvm
tags: [jvm, architecture, sample]
---

# Domain classes do not depend on web or persistence adapters

## Context

When core domain types import HTTP controllers or database repositories directly, business logic becomes impossible to test without framework plumbing and storage drivers.

## Decision

Classes under `com.acme.billing.domain..` must not access `com.acme.billing.web..` or `com.acme.billing.persistence..`, and package layers remain strictly ordered.

## Alternatives considered

- Document the package boundary in a wiki page: architectural drift creeps in under delivery pressure unless bytecode checks enforce it.

## Consequences

Any domain class referencing a web or persistence adapter fails `ipso check archunit`. Persistence and web packages depend inward on the domain instead.

## Verification

`javac --release 17` compiles the sources and `ipso check archunit` evaluates the compiled ArchUnit rules against the class files.
