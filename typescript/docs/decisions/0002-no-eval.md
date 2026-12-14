---
edr: 1
id: 01M9TVA5XE3VP37CTTVCYGBRW2
slug: no-eval
title: "TypeScript code does not evaluate dynamic strings"
status: accepted
owner: team:security
scope:
  - org: ipsofacto-io
    repo: "ipsofacto-io/examples"
valid_from: 2026-12-14
valid_to: null
review_by: 2027-12-14
supersedes: []
criticality: blocking
checks:
  - engine: semgrep
    ref: ipso:javascript/no-eval
waivers: []
sources:
  - type: spec
    url: https://github.com/ipsofacto-io/examples/tree/main/typescript
tags: [typescript, security, sample]
---

# TypeScript code does not evaluate dynamic strings

## Context

Calling `eval()` or `new Function()` executes arbitrary code at runtime and turns untrusted inputs or template strings into remote code execution risks.

## Decision

TypeScript and JavaScript services must not call `eval` or `new Function`.

## Alternatives considered

- Rely on static TypeScript types alone: `eval` is a built-in global that passes strict typechecking.

## Consequences

Any dynamic string evaluation fails `ipso check semgrep`. Expressions that need configuration must use a data-driven parser or explicit lookup table.

## Verification

`ipso check semgrep services` evaluates the built-in `ipso:javascript/no-eval` template on all service source files.
