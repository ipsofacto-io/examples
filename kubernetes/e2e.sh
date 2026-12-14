#!/usr/bin/env bash
# Renders the sample chart and overlays with the pinned tools and checks both Kyverno and Gatekeeper verdicts.
# ipso, helm, kustomize, kyverno, and gator must be on PATH at the releases ipso pins.
set -euo pipefail

cd "$(dirname "$0")"

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

# check <engine> <wanted exit> <text the output must hold> <directory>
check() {
  local engine="$1" want="$2" text="$3" dir="$4" got=0 output
  output="$(ipso check "$engine" "$dir" 2>&1)" || got=$?
  printf '%s\n' "$output"
  [ "$got" -eq "$want" ] || fail "${engine} ${dir}: exit ${got}, want ${want}"
  case "$output" in
    *"$text"*) ;;
    *) fail "${engine} ${dir}: the output does not hold \"${text}\"" ;;
  esac
}

trap 'rm -rf rendered' EXIT

ipso check
ipso compile

echo "== a chart with compliant values passes Kyverno and Gatekeeper"
ipso render helm helm/api --out rendered/helm-pass
check kyverno 0 "run-as-non-root: checks[0] (block): pass" rendered/helm-pass
check gatekeeper 0 "require-owner-label: checks[0] (block): pass" rendered/helm-pass

echo "== a chart with values that run as root fails Kyverno"
ipso render helm helm/api --values helm/values-root.yaml --out rendered/helm-root
check kyverno 1 "run-as-non-root: checks[0] (block): default/Pod/ipso-api: runAsNonRoot must be true" rendered/helm-root

echo "== a chart without an owner label fails Gatekeeper"
ipso render helm helm/api --values helm/values-no-owner.yaml --out rendered/helm-no-owner
check gatekeeper 1 "require-owner-label: checks[0] (block):" rendered/helm-no-owner

echo "== a compliant overlay passes Kyverno and Gatekeeper"
ipso render kustomize kustomize/overlays/prod --out rendered/kustomize-pass
check kyverno 0 "run-as-non-root: checks[0] (block): pass" rendered/kustomize-pass
check gatekeeper 0 "require-owner-label: checks[0] (block): pass" rendered/kustomize-pass

echo "== an overlay that runs as root fails Kyverno"
ipso render kustomize kustomize/overlays/root --out rendered/kustomize-root
check kyverno 1 "run-as-non-root: checks[0] (block): " rendered/kustomize-root

echo "== an overlay without an owner label fails Gatekeeper"
ipso render kustomize kustomize/overlays/no-owner --out rendered/kustomize-no-owner
check gatekeeper 1 "require-owner-label: checks[0] (block):" rendered/kustomize-no-owner

echo "== a container overriding pod runAsNonRoot to false fails Kyverno"
mkdir -p rendered/container-override
cat > rendered/container-override/pod.yaml <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: override-api
  labels:
    owner: team-platform
spec:
  securityContext:
    runAsNonRoot: true
  containers:
    - name: api
      image: registry.example.test/api:1.0.0
      securityContext:
        runAsNonRoot: false
        runAsUser: 0
EOF
check kyverno 1 "run-as-non-root: checks[0] (block): default/Pod/override-api: runAsNonRoot must be true" rendered/container-override

echo "PASS: Helm and Kustomize manifests pass both Kyverno and Gatekeeper checks, and violations block"
