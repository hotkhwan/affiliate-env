# affiliate-env

`affiliate-env` is the future public desired-state repository for the Affiliate
Mission Zero workloads. It will own reviewed, declarative application desired
state for D4; it does not own application source code, platform installation,
cluster-wide infrastructure, secrets, or runtime contracts.

This repository is public for operational transparency, but it is **not open
source**. See `NOTICE`. No license is granted.

## Current state

This commit is repository hygiene and governance bootstrap only. There are no
Kubernetes manifests, application settings, environment values, images, routes,
secrets, or deployment automation here, and nothing in this repository is
currently deployable.

D4 remains blocked until the hub governance migration, external repository
bootstrap and protection, replacement C1 contracts, and all earlier delivery
prerequisites have been reviewed and approved. See `docs/governance.md` and
`docs/status/repository-bootstrap.md`.

## Source of truth

After those gates pass, this repository becomes the desired-state source of
truth only for the reviewed D4 scope. Hub documentation remains the contract
home, application repositories own their application behavior, `core-ksys`
owns the audited exact-revision prepare/commit authority, and the deployment
repository owns cluster infrastructure and CI/CD definitions.

## Branch flow

`feat/*` -> reviewed pull request -> `develop` -> reviewed promotion -> `main`

Every merge requires its own REVIEW and explicit approval. Deployable revisions
must be immutable full commit SHAs; branches and tags are not deployment
authority. No pipeline or image updater may write desired state into this
repository.

## Security

Never commit credentials, private keys, kubeconfigs, rendered manifests, or
environment files. Follow `SECURITY.md` for private vulnerability disclosure.
Run `scripts/check-repository-hygiene.sh` before proposing a change.
