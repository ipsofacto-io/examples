---
edr: 1
id: 01MACW3J99JWF5B5TSSPKYY15X
slug: ci-job-bound
title: "The unit job finished successfully"
status: accepted
owner: team:platform
scope:
  - org: ipsofacto-io
    repo: "ipsofacto-io/examples"
valid_from: 2026-12-21
valid_to: null
review_by: 2027-12-21
supersedes: []
criticality: blocking
checks:
  - engine: ci-binding
    job: unit
waivers: []
sources:
  - type: spec
    url: https://github.com/ipsofacto-io/examples/tree/main/supply-chain
tags: [ci, evidence, sample]
---

# The unit job finished successfully

## Context

A merge gate that only reads the plan can miss a failed unit job.

## Decision

The GitHub Actions job named `unit` concluded `success` for the commit under test.

## Alternatives considered

- Treat a missing job as a pass: a skipped workflow would look green.

## Consequences

`ipso check ci` fails closed when `unit` is missing, unfinished, or not `success`.

## Verification

`ipso check ci` reads a local evidence JSON file and a commit SHA.
