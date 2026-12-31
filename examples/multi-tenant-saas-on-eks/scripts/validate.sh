#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

for tool in kubectl aws; do
  command -v "$tool" >/dev/null 2>&1 || {
    echo "Missing required tool: $tool"
    exit 1
  }
done

if command -v yamllint >/dev/null 2>&1; then
  yamllint .
else
  echo "yamllint not installed; skipping YAML lint."
fi

kubectl cluster-info >/dev/null
kubectl get crd resourcegraphdefinitions.kro.run >/dev/null
kubectl get crd buckets.s3.services.k8s.aws >/dev/null

echo "Checks passed. Follow staged deployment in README.md."