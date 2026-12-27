---
edr: 1
id: 01MACW3J943YFJDCR8JD96HPYA
slug: ssh-not-open
title: "Security groups do not open SSH to the world"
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
  - engine: checkov
    ref: CKV_AWS_24
waivers: []
sources:
  - type: spec
    url: https://github.com/ipsofacto-io/examples/tree/main/supply-chain
tags: [checkov, evidence, sample]
---

# Security groups do not open SSH to the world

## Context

A security group that allows port 22 from `0.0.0.0/0` is reachable from the internet.

## Decision

Checkov finding CKV_AWS_24 is not present in a finished scan.

## Alternatives considered

- Trust a scan that did not finish: a missing result would look like a pass.

## Consequences

`ipso check checkov` fails when CKV_AWS_24 failed, and it fails closed when the report is empty of that id after a broken scan.

## Verification

`ipso check checkov` reads the captured Checkov JSON fixtures.
