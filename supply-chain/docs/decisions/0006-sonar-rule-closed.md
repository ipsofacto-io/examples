---
edr: 1
id: 01MACW3J9E0PT35VQX0TJXRGWY
slug: sonar-rule-closed
title: "The SonarQube SQL rule stays closed"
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
  - engine: sonarqube
    ref: sql-injection
    job: sonarqube
    mode: block
waivers: []
sources:
  - type: spec
    url: https://github.com/ipsofacto-io/examples/tree/main/supply-chain
tags: [sonarqube, evidence, sample]
---

# The SonarQube SQL rule stays closed

## Context

A SonarQube rule for SQL injection stays open until the query is parameterized.

## Decision

Finding id `sql-injection` is not open.

## Alternatives considered

- Treat a failed Sonar scan as a pass.

## Consequences

`ipso check sonarqube` fails when the id is open.

## Verification

`ipso check sonarqube` reads a local evidence JSON file.
