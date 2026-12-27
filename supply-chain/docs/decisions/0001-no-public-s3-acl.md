---
edr: 1
id: 01MACW3J910JTEPHZK542WJKKK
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
    url: https://github.com/ipsofacto-io/examples/tree/main/supply-chain
tags: [terraform, baseline, bundle, sample]
---

# S3 buckets have no public ACL

## Context

A public canned ACL on an S3 bucket exposes artifacts to the internet. A team adopting the decision may already have that finding.

## Decision

No S3 bucket or bucket ACL resource in Terraform plans sets a public canned ACL.

## Alternatives considered

- Fail the first check on every existing public ACL: adoption stalls until every old finding is gone.

## Consequences

`ipso baseline create plan` records the existing finding. A later `ipso check plan --bundle` still fails a new public ACL.

## Verification

`e2e.sh` creates a baseline from the failing plan, packs and signs a bundle, and checks both plans through that bundle.
