# Repository governance

## Scope and ownership

`affiliate-env` is the dedicated D4 desired-state source of truth for reviewed
Affiliate Mission Zero application workloads. Its authority is deliberately
narrow:

- it may eventually describe digest-pinned application workloads and private
  routes defined by approved hub contracts;
- it does not own application behavior, identity or data schemas, cluster
  installation, CI/CD definitions, infrastructure update policy, secrets, or
  contract invention;
- hub documentation remains the contract home, while each implementation owner
  retains its authority defined by the approved governance plan.

## D4 exact-SHA authority

A desired-state change is authoritative only after a reviewed pull request is
merged and identified by its full immutable commit SHA. A branch name, tag,
image tag, shortened SHA, local working tree, rendered output, or pipeline
workspace is never deployment authority.

The deployment revision chain must follow these controls when D4 is enabled:

1. A reviewed D4 commit pins verified image index digests, a release-manifest
   hash, and contract-approved non-secret runtime configuration.
2. `core-ksys` performs an operator-owned audited prepare/commit action limited
   solely to the Argo application target revision.
3. Prepare verifies the reviewed new full SHA, expected current full SHA,
   signed handoff/update evidence, and rendered policy, then returns a
   short-lived inventory hash.
4. Commit requires the approval reference and compare-and-set from the expected
   current full SHA to the reviewed new full SHA, followed by readback and audit.
5. Argo synchronization remains manual. Drift from the recorded full SHA fails
   closed. Rollback uses the same reviewed flow and the recorded previous full
   SHA.

The revision action cannot accept a branch or tag and cannot edit any other Argo
field. Image updaters, pipelines, bots, and application repositories may not
self-write desired state here.

## Branch and review flow

Changes use `feat/*` -> reviewed pull request -> `develop` -> reviewed promotion
-> `main`. Every merge requires a REVIEW block and explicit approval. Required
checks, branch protection, signed release tags, anonymous clone policy, and
webhooks must be established through the separately approved external-repo
bootstrap; this local scaffold does not grant or simulate those controls.

## Current pre-contract block

This repository is intentionally non-deployable. D4 work must not begin until:

- G0 governance migration is approved;
- R0 creates the remote repository and proves owners/admins, branch protection,
  review rules, required checks, signed release tags, anonymous cloning,
  webhooks, session mapping, and status reporting;
- replacement C1 contracts are stable and architecture/security reviewed; and
- every prerequisite before D4 in the approved delivery DAG has exact-SHA
  evidence and its own explicit approval.

Until then, no Kubernetes manifests, images, application configuration, secrets,
environment values, URLs, runtime implementation, deployment workflow, or C1
schema belongs in this repository.
