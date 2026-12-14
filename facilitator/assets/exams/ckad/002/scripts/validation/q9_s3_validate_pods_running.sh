#!/bin/bash
set -o pipefail
kubectl get deployment broken-deployment -n troubleshooting -o json | jq -e '
  .status.observedGeneration == .metadata.generation and
  .spec.replicas == 3 and .status.readyReplicas == 3 and
  .status.availableReplicas == 3 and .status.updatedReplicas == 3 and .status.replicas == 3
' >/dev/null || { echo "Deployment must have three updated, ready and available replicas"; exit 1; }
