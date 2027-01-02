#!/bin/bash

# Validate that the container causing the load has a CPU limit.
# Any limit counts here. The exact values are checked in the next step.
CPU_LIMIT=$(kubectl get pod logging-pod -n troubleshooting -o jsonpath='{.spec.containers[?(@.name=="cpu-consumer")].resources.limits.cpu}' 2>/dev/null)

if [[ -n "$CPU_LIMIT" ]]; then
    exit 0
else
    echo "The container causing the high CPU usage has no CPU limit."
    exit 1
fi
