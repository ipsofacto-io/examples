---
edr: 1
id: 01M9TVA5XJ8S99871HRD5CJRZB
slug: no-public-s3-acl
title: "S3 buckets have no public ACL"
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
  - engine: opa
    target: terraform-plan
    ref: ipso:aws/s3-no-public-acl
waivers: []
sources:
  - type: spec
    url: https://github.com/ipsofacto-io/examples/tree/main/terraform
tags: [terraform, aws, storage, sample]
---

# S3 buckets have no public ACL

## Context

A single `public-read` or `public-read-write` ACL on an S3 bucket exposes internal artifacts or backups to the entire internet.

## Decision

No S3 bucket or bucket ACL resource in Terraform plans sets a public canned ACL.

## Alternatives considered

- Alert only after `terraform apply` via cloud posture scanning: public exposure already happened before anyone responds.

## Consequences

Any Terraform plan creating or modifying an S3 bucket with a public ACL fails `ipso check plan`. Public static assets require an explicit, time-bounded waiver.

## Verification

`ipso check plan` evaluates the built-in `ipso:aws/s3-no-public-acl` template on every Terraform plan JSON.
