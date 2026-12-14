---
edr: 1
id: 01M9TVA5XFATE1MR5BJY6M2843
slug: no-floating-promises
title: "Promises are awaited or explicitly handled"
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
  - engine: eslint
    target: typescript
    ref: rules/eslint.json
waivers: []
sources:
  - type: spec
    url: https://github.com/ipsofacto-io/examples/tree/main/typescript
tags: [typescript, reliability, sample]
---

# Promises are awaited or explicitly handled

## Context

An unawaited Promise rejects silently or crashes the process out of band, hiding failed writes and billing updates from the caller.

## Decision

Every Promise returned inside `services/` must be awaited, returned to the caller, or handled with `.catch()`.

## Alternatives considered

- Add a global `unhandledRejection` listener: a process-level handler cannot tell which request failed or recover state cleanly.

## Consequences

Any floating Promise fails `ipso check eslint`. Async side effects must be awaited or explicitly handled before returning.

## Verification

`ipso check eslint services` evaluates the compiled type-aware ESLint rule on all TypeScript files under `services/`.
