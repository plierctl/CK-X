#!/bin/bash

# Validate that render has the requested resources
CPU_REQUEST=$(kubectl get deployment render -n sandbox-team -o jsonpath='{.spec.template.spec.containers[0].resources.requests.cpu}' 2>/dev/null)
MEMORY_REQUEST=$(kubectl get deployment render -n sandbox-team -o jsonpath='{.spec.template.spec.containers[0].resources.requests.memory}' 2>/dev/null)
CPU_LIMIT=$(kubectl get deployment render -n sandbox-team -o jsonpath='{.spec.template.spec.containers[0].resources.limits.cpu}' 2>/dev/null)
MEMORY_LIMIT=$(kubectl get deployment render -n sandbox-team -o jsonpath='{.spec.template.spec.containers[0].resources.limits.memory}' 2>/dev/null)

if [[ "$CPU_REQUEST" == "100m" &&
      "$MEMORY_REQUEST" == "128Mi" &&
      "$CPU_LIMIT" == "200m" &&
      "$MEMORY_LIMIT" == "256Mi" ]]; then
    exit 0
else
    echo "The resources of Deployment 'render' are not correct."
    echo "Found CPU request: $CPU_REQUEST (expected: 100m)"
    echo "Found memory request: $MEMORY_REQUEST (expected: 128Mi)"
    echo "Found CPU limit: $CPU_LIMIT (expected: 200m)"
    echo "Found memory limit: $MEMORY_LIMIT (expected: 256Mi)"
    exit 1
fi
