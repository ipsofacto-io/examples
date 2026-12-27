---
edr: 1
id: 01MACW3J8WR6HRXEKMZ0EDTRE5
slug: no-pickle
title: "Python deserialization does not use pickle"
status: accepted
owner: team:security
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
  - engine: semgrep
    ref: ipso:python/no-pickle
waivers: []
sources:
  - type: spec
    url: https://github.com/ipsofacto-io/examples/tree/main/python
tags: [python, security, sample]
---

# Python deserialization does not use pickle

## Context

`pickle` loads arbitrary objects. A payload from disk or the network can run code in the process that unpickles it.

## Decision

Application code does not call `pickle.load` or `pickle.loads`.

## Alternatives considered

- Restrict pickle to a trusted directory: a later caller can still pass an untrusted path.

## Consequences

`ipso check semgrep shop` fails on a pickle load.

## Verification

`ipso check semgrep shop` runs the built-in `ipso:python/no-pickle` template.
