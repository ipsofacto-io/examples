---
edr: 1
id: 01MACW3J9BTSB7C1VT9WAV8NMN
slug: wiz-control-closed
title: "The Wiz public-bucket control stays closed"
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
  - engine: wiz
    ref: wiz-public-bucket
    job: wiz
    mode: block
waivers: []
sources:
  - type: spec
    url: https://github.com/ipsofacto-io/examples/tree/main/supply-chain
tags: [wiz, evidence, sample]
---

# The Wiz public-bucket control stays closed

## Context

A Wiz control for a public bucket stays open until the bucket policy changes.

## Decision

Finding id `wiz-public-bucket` is not open.

## Alternatives considered

- Skip Wiz when the scan failed: that would hide an unfinished scan.

## Consequences

`ipso check wiz` fails when the id is open.

## Verification

`ipso check wiz` reads a local evidence JSON file.
