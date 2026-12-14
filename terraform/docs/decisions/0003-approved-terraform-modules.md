---
edr: 1
id: 01M9TVA5XMJ2Y4ZK7SSQT9JEJF
slug: approved-terraform-modules
title: "Terraform plans use only approved module sources"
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
    ref: policies/approved-modules.rego
waivers: []
sources:
  - type: spec
    url: https://github.com/ipsofacto-io/examples/tree/main/terraform
tags: [terraform, supply-chain, sample]
---

# Terraform plans use only approved module sources

## Context

Pulling arbitrary third-party Terraform modules from unvetted Git repositories introduces unreviewed IAM policies, security defaults, and supply-chain risk into production accounts.

## Decision

Every root module call in a Terraform plan must source from `registry.terraform.io/ipsofacto-io/` or a repository-local `./modules/` path.

## Alternatives considered

- Maintain an informal wiki list of recommended modules: engineers copy snippets from external docs and bypass the list.

## Consequences

Any Terraform plan calling an unapproved module source fails `ipso check plan`. New external modules must be vetted and mirrored under the approved registry namespace.

## Verification

`ipso check plan` evaluates `policies/approved-modules.rego` against `configuration.root_module.module_calls` in the Terraform plan JSON.
