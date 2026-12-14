#!/bin/bash
# Expected secure-app Pod to be Running and Ready
resource=$(kubectl get pod secure-app -n security -o json) || exit 1

if ! jq -e '
    .status.phase == "Running" and
    any(.status.conditions[]?; .type == "Ready" and .status == "True")
' <<< "$resource" >/dev/null; then
    echo "Expected secure-app Pod to be Running and Ready"
    jq -c '{phase: .status.phase, conditions: .status.conditions}' <<< "$resource" >&2
    exit 1
fi
