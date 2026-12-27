---
edr: 1
id: 01MACW3J9G6CK78990P200CEVY
slug: dependabot-alert-closed
title: "The Dependabot advisory stays closed"
status: accepted
owner: team:security
scope:
  - org: ipsofacto-io
    repo: "ipsofacto-io/examples"
valid_from: 2026-12-21
valid_to: null
review_by: 2027-12-21
supersedes: []
criticality: blocking
checks:
  - engine: dependabot
    ref: GHSA-35jh-r3h4-6jhm
    job: dependabot
    mode: block
waivers: []
sources:
  - type: spec
    url: https://github.com/ipsofacto-io/examples/tree/main/supply-chain
tags: [dependabot, evidence, sample]
---

# The Dependabot advisory stays closed

## Context

An open Dependabot alert stays until the lockfile moves past the advisory.

## Decision

GHSA-35jh-r3h4-6jhm is not an open alert.

## Alternatives considered

- Ignore Dependabot when the export failed.

## Consequences

`ipso check dependabot` fails when the GHSA id is open.

## Verification

`ipso check dependabot` reads a local evidence JSON file.
