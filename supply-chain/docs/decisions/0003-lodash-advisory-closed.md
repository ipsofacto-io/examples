---
edr: 1
id: 01MACW3J96680ZDZEKMTNJXZ4Q
slug: lodash-advisory-closed
title: "The lodash advisory stays closed"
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
  - engine: snyk
    target: code
    ref: SNYK-JS-LODASH-590103
    job: snyk
    mode: block
waivers: []
sources:
  - type: spec
    url: https://github.com/ipsofacto-io/examples/tree/main/supply-chain
tags: [snyk, evidence, sample]
---

# The lodash advisory stays closed

## Context

An open Snyk finding for lodash stays in the lockfile until someone upgrades it.

## Decision

SNYK-JS-LODASH-590103 is not an open finding.

## Alternatives considered

- Ignore scanner failures: a scan that did not finish would look like a clean tree.

## Consequences

`ipso check snyk` fails when the id is open, and it errors when `status` is `failed`.

## Verification

`ipso check snyk` reads a local evidence JSON file.
