---
edr: 1
id: 01M9TVA5XDJ0W6A7DYV2B0VCMS
slug: service-import-boundaries
title: "Services do not import another service's internal package"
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
  - engine: depcruise
    ref: rules/depcruise.json
waivers: []
sources:
  - type: spec
    url: https://github.com/ipsofacto-io/examples/tree/main/typescript
tags: [typescript, architecture, sample]
---

# Services do not import another service's internal package

## Context

When services reach directly into another service's `internal/` directory, refactoring one module breaks callers across the monorepo and turns independent services into a coupled tangle.

## Decision

Every TypeScript service imports other services only through their public entrypoint (`services/<name>/index.ts`) and never from `services/<other>/internal/`.

## Alternatives considered

- Review imports manually during code review: reviewers miss relative paths across large diffs.

## Consequences

Any cross-service import of an `internal/` module fails `ipso check depcruise`. Callers must go through the owning service's exported interface.

## Verification

`ipso check depcruise services` runs the compiled dependency-cruiser rules on every TypeScript source file.
