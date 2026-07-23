# Security policy

## Reporting a vulnerability

Do not disclose vulnerabilities in a public issue. Before this repository is
created as a public remote, R0 must enable and verify GitHub private
vulnerability reporting. Public bootstrap is blocked until that private report
path has been tested without exposing report contents.

After activation, use the repository's GitHub **Security** -> **Report a
vulnerability** workflow. If that feature is unavailable or fails, do not open
a public issue or invent a new contact address. Contact the repository owner
privately through an established operator channel and ask for the approved
private disclosure path without sending exploit details in the first message.

Include the affected full commit SHA, the smallest safe reproduction, expected
impact, and a suggested mitigation when available. Do not include credentials,
private keys, personal data, production evidence, or live exploit material.
Maintainers will acknowledge the report and coordinate disclosure after a fix
is available.

## Secret handling

This repository must never contain plaintext or encrypted secrets, environment
files, private keys, kubeconfigs, rendered manifests, tokens, passwords, or
credential-bearing evidence. Secret values belong in the separately governed
secret source of truth and operator-controlled provisioning flow.

If secret material is committed, do not merely delete it in a follow-up commit.
Privately notify the repository owner immediately so the credential can be
revoked and repository history can be handled through a reviewed incident
process.

## Supported revisions

Before the first approved D4 release, no deployable revision is supported.
After release, support applies only to reviewed exact commit SHAs recorded by
the desired-state revision chain; mutable branch or tag names are not evidence
of a supported deployment.
