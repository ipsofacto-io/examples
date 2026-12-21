---
edr: 1
id: 01MACW3J8T1YT0G67VC1NTVJFK
slug: shop-import-boundaries
title: "Shop packages keep their import boundaries"
status: accepted
owner: team:platform
scope:
  - org: ipsofacto-io
    repo: "ipsofacto-io/examples"
    paths: ["shop/**"]
valid_from: 2026-12-21
valid_to: null
review_by: 2027-12-21
supersedes: []
criticality: blocking
checks:
  - engine: importlinter
    ref: .importlinter
waivers: []
sources:
  - type: spec
    url: https://github.com/ipsofacto-io/examples/tree/main/python
tags: [python, architecture, sample]
---

# Shop packages keep their import boundaries

## Context

When the domain package imports infrastructure, or billing imports shipping, a change in one adapter forces a rebuild of packages that should stay independent.

## Decision

`shop.api` may import `shop.domain`. `shop.domain` must not import `shop.infra`. `shop.billing` and `shop.shipping` stay independent of each other.

## Alternatives considered

- Review imports by hand: reviewers miss a new import in a large package.

## Consequences

`ipso check importlinter .` fails when a package crosses a forbidden boundary.

## Verification

`ipso check importlinter .` runs the compiled import-linter contracts on the Python sources.
