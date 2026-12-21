---
edr: 1
id: 01MACW3J8ZJCHCEVN3G11C7ZKQ
slug: money-is-int64
title: "Money fields use int64"
status: accepted
owner: team:platform
scope:
  - org: ipsofacto-io
    repo: "ipsofacto-io/examples"
    paths: ["services/**"]
valid_from: 2026-12-21
valid_to: null
review_by: 2027-12-21
supersedes: []
criticality: blocking
checks:
  - engine: opa
    target: agent-edit
    ref: policy/no-float.rego
    mode: block
waivers: []
sources:
  - type: spec
    url: https://github.com/ipsofacto-io/examples/tree/main/agents
tags: [agents, hooks, mcp, sample]
---

# Money fields use int64

## Context

A floating money field loses cents. An agent that writes `float64` into a payment service repeats that bug.

## Decision

Money fields use int64, not float64.

## Alternatives considered

- Catch the type in code review only: an agent can land the edit before a person sees it.

## Consequences

`ipso hook` denies a write that puts `float64` in `services/`. `ipso mcp` reports the same decision through `decisions.applicable` and `checks.evaluate`.

## Verification

`ipso hook claude-code PreToolUse` and the stdio MCP client in `mcp-demo.py` both exercise this decision offline.
