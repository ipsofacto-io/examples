---
edr: 1
id: 01M9TVA5XN78G07J3D4PPRGCKP
slug: require-owner-label
title: "Workloads carry an owner label"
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
    target: gatekeeper
    ref: policies/require-owner-label.yaml
waivers: []
sources:
  - type: spec
    url: https://github.com/ipsofacto-io/examples/tree/main/kubernetes
tags: [kubernetes, gatekeeper, sample]
---

# Workloads carry an owner label

## Context

Unlabeled Kubernetes workloads cannot be routed to an owning team during incidents, cost attribution, or vulnerability remediation.

## Decision

Every Pod and Deployment manifest must set a non-empty `metadata.labels.owner` label.

## Alternatives considered

- Enforce labels only in the cluster admission webhook: teams discover missing metadata after merge during deployment.

## Consequences

Any rendered manifest missing `metadata.labels.owner` fails `ipso check gatekeeper` during pull request validation.

## Verification

`ipso render` writes the Helm and Kustomize manifests, and `ipso check gatekeeper` evaluates the compiled Gatekeeper template and constraint via `gator`.
