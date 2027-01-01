#!/bin/bash
# The container causing the load must have a CPU limit. Exact values are graded in step 2.
resource=$(kubectl get pod logging-pod -n troubleshooting -o json) || exit 1

if ! jq -e '
    any(.spec.containers[]; .name == "cpu-consumer" and .resources.limits.cpu != null)
' <<< "$resource" >/dev/null; then
    echo "The container causing the high CPU usage has no CPU limit"
    jq -c '[.spec.containers[] | {name, resources}]' <<< "$resource" >&2
    exit 1
fi
