---
edr: 1
id: 01M9TVA5XHMRGX0BGDEE9861KV
slug: sql-no-string-query
title: "Java SQL queries use parameterized placeholders"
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
    ref: ipso:java/sql-no-string-query
waivers: []
sources:
  - type: spec
    url: https://github.com/ipsofacto-io/examples/tree/main/jvm
tags: [jvm, security, sample]
---

# Java SQL queries use parameterized placeholders

## Context

Building SQL statements with string concatenation or dynamic variables passed to `prepareStatement` or `executeQuery` opens the application to SQL injection.

## Decision

Every JDBC query passes a constant SQL literal with `?` parameter placeholders and binds inputs through `PreparedStatement` setters.

## Alternatives considered

- Escape input strings manually before concatenating: manual escaping is brittle across SQL dialects and easy to forget.

## Consequences

Any non-literal SQL string passed to JDBC execution methods fails `ipso check semgrep`.

## Verification

`ipso check semgrep src` evaluates the built-in `ipso:java/sql-no-string-query` template on all Java source files.
