---
edr: 1
id: 01M9TVA5XK7XYZHC02BYH9JRHP
slug: postgres-only
title: "New relational datastores use PostgreSQL"
status: accepted
owner: team:platform
scope:
  - org: ipsofacto-io
    repo: "ipsofacto-io/examples"
valid_from: 2026-12-14
valid_to: null
review_by: 2027-12-14
supersedes: []
criticality: blocking
checks:
  - engine: opa
    target: terraform-plan
    ref: ipso:terraform/postgres-only
waivers: []
sources:
  - type: spec
    url: https://github.com/ipsofacto-io/examples/tree/main/terraform
tags: [terraform, database, sample]
---

# New relational datastores use PostgreSQL

## Context

Running multiple database engines multiplies backup procedures, upgrade runbooks, security patching, and on-call expertise across the platform team.

## Decision

All new managed database instances provisioned through Terraform use PostgreSQL (`postgres` or `aurora-postgresql`).

## Alternatives considered

- Let every service pick its own database engine: operational overhead grows faster than the team.

## Consequences

Any Terraform plan introducing MySQL, DynamoDB, or another non-PostgreSQL engine fails `ipso check plan` unless covered by a reviewed waiver.

## Verification

`ipso check plan` evaluates the built-in `ipso:terraform/postgres-only` template against the Terraform plan JSON.
