#!/usr/bin/env bash
set -euo pipefail

repo_root="$(git rev-parse --show-toplevel)"
cd "$repo_root"

forbidden_path_pattern='(^|/)(\.env($|\.)|[^/]*\.env($|\.)|secrets?(/|$)|private(/|$)|credentials?(/|$)|\.age(/|$)|\.aws(/|$)|\.azure(/|$)|\.config/gcloud(/|$)|\.docker/config\.json$|\.kube(/|$)|kube-?config($|\.)|[^/]*\.kubeconfig($|\.)|admin\.conf($|\.)|k3s(-[^/]*)?\.ya?ml$|rendered(-manifests)?(/|$)|rendered-[^/]*\.(ya?ml|json)$|[^/]*\.rendered\.(ya?ml|json)$|artifacts?(/|$)|evidence(/|$)|test-results(/|$)|[^/]*\.(log|har|pcap[^/]*)$|[^/]*\.(key|pem|p12|pfx|jks|keystore|agekey|age-identity)$|age-identity[^/]*$|id_(rsa|ed25519|ecdsa|dsa)($|\.)|\.netrc$|\.npmrc$|\.pypirc$|auth\.json$|credentials\.json$|[^/]*-credentials\.json$|service-account[^/]*\.json$)|^id_[^/]*$|(^|/)\.ssh/id_[^/]*$'

tracked_files="$(git ls-files)"
if printf '%s\n' "$tracked_files" | grep -Eiq "$forbidden_path_pattern"; then
  printf 'error: forbidden secret, key, kubeconfig, or rendered path is tracked\n' >&2
  printf '%s\n' "$tracked_files" | grep -Ei "$forbidden_path_pattern" >&2
  exit 1
fi

private_key_pattern='BEGIN [A-Z0-9 ]*PRIVATE'' KEY'
age_key_pattern='AGE-SECRET-KEY-''[A-Z0-9]+'
cloud_key_pattern='(AKIA|ASIA)''[0-9A-Z]{16}'
github_token_pattern='(gh[pousr]''_[A-Za-z0-9]{20,}|github_pat_''[A-Za-z0-9_]{20,})'
jwt_pattern='[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{20,}'
authorization_pattern='Authorization[[:space:]]*:[[:space:]]*Bearer[[:space:]]+[A-Za-z0-9._~+/-]{8,}'
bearer_pattern='Bearer[[:space:]]+(eyJ|[A-Za-z0-9._~+/-]{20,})'
assigned_secret_pattern='(password|passwd|client_secret|api_key|access_token|refresh_token|secret_key|private_key)[[:space:]]*[:=][[:space:]]*[^<{$[:space:]][^[:space:]]{7,}'
secret_pattern="${private_key_pattern}|${age_key_pattern}|${cloud_key_pattern}|${github_token_pattern}|${jwt_pattern}|${authorization_pattern}|${bearer_pattern}|${assigned_secret_pattern}"

ignored_path_probes=(
  '.env.local'
  'secrets/value.txt'
  'artifacts/result.txt'
  'evidence/report.txt'
  'test-results/results.xml'
  'debug.log'
  'session.har'
  'capture.pcapng'
  'id_ecdsa'
  'id_operator'
  '.ssh/id_operator'
  'age-identity.txt'
  'operator.agekey'
  'admin.conf'
  'k3s.yaml'
  'kubeconfig.dev'
  'cluster.kubeconfig'
  'rendered/manifests.yaml'
  'release.rendered.yaml'
  '.netrc'
  '.npmrc'
  '.docker/config.json'
  'credentials.json'
  'service-account-key.json'
)

for probe in "${ignored_path_probes[@]}"; do
  if ! git check-ignore --quiet --no-index -- "$probe"; then
    printf 'error: adversarial path is not ignored: %s\n' "$probe" >&2
    exit 1
  fi
done

allowed_path_probes=(
  'src/id_parser.go'
  'docs/artifact-policy.md'
  'config/authorization-schema.json'
  'fixtures/public-certificate.crt'
)

for probe in "${allowed_path_probes[@]}"; do
  if git check-ignore --quiet --no-index -- "$probe"; then
    printf 'error: legitimate source path is ignored too broadly: %s\n' "$probe" >&2
    exit 1
  fi
done

secret_content_probes=(
  'AGE-SECRET-KEY-1QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ'
  'ASIAABCDEFGHIJKLMNOP'
  'github_pat_11AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
  'Authorization: Bearer definitely-secret-token-value'
  'eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJhZHZlcnNhcmlhbC1wcm9iZSJ9.signaturevaluewithmorethan20chars'
  '-----BEGIN OPENSSH PRIVATE KEY-----'
  'client_secret=definitely-not-a-placeholder'
)

for probe in "${secret_content_probes[@]}"; do
  if ! grep -Eq "$secret_pattern" <<<"$probe"; then
    printf 'error: secret heuristic missed an adversarial content probe\n' >&2
    exit 1
  fi
done

if git grep -nEI -- "$secret_pattern" -- . ':!scripts/check-repository-hygiene.sh'; then
  printf 'error: possible secret material found in tracked content\n' >&2
  exit 1
fi

if git grep -nE '^(<<<<<<<|=======|>>>>>>>)' -- .; then
  printf 'error: unresolved merge-conflict marker found\n' >&2
  exit 1
fi

printf 'repository hygiene checks passed\n'
