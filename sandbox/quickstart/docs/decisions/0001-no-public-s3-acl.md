---
edr: 1
id: 01MACW40QK8H2N5P7R9T1V3W5X
slug: no-public-s3-acl
title: "S3 buckets have no public ACL"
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
  - engine: opa
    target: terraform-plan
    ref: ipso:aws/s3-no-public-acl
waivers: []
sources:
  - type: spec
    url: https://github.com/ipsofacto-io/examples/tree/main/sandbox/quickstart
tags: [quickstart, sample]
---

# S3 buckets have no public ACL

## Context

A public canned ACL on an S3 bucket exposes artifacts to the internet.

## Decision

No S3 bucket or bucket ACL resource in Terraform plans sets a public canned ACL.

## Alternatives considered

- Review every plan by hand: a check on the plan JSON catches the ACL before apply.

## Consequences

`ipso check` accepts this record. `ipso explain no-public-s3-acl` prints the decision in force.

## Verification

`ipso check` validates the record. `ipso explain no-public-s3-acl` names the slug.
