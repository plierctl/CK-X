#!/bin/bash
# Expected three updated, ready and available replicas of the current deployment generation
resource=$(kubectl get deployment broken-deployment -n troubleshooting -o json) || exit 1

if ! jq -e '
    .status.observedGeneration == .metadata.generation and
    .spec.replicas == 3 and
    .status.readyReplicas == 3 and
    .status.availableReplicas == 3 and
    .status.updatedReplicas == 3 and
    .status.replicas == 3
' <<< "$resource" >/dev/null; then
    echo "Expected three updated, ready and available replicas of the current deployment generation"
    jq -c '{generation: .metadata.generation, desired: .spec.replicas, status: .status}' <<< "$resource" >&2
    exit 1
fi
