#!/bin/bash

# Validate that containers without resources get defaults
CPU_REQUEST=$(kubectl get limitrange container-defaults -n sandbox-team -o jsonpath='{.spec.limits[?(@.type=="Container")].defaultRequest.cpu}' 2>/dev/null)
MEMORY_REQUEST=$(kubectl get limitrange container-defaults -n sandbox-team -o jsonpath='{.spec.limits[?(@.type=="Container")].defaultRequest.memory}' 2>/dev/null)
CPU_LIMIT=$(kubectl get limitrange container-defaults -n sandbox-team -o jsonpath='{.spec.limits[?(@.type=="Container")].default.cpu}' 2>/dev/null)
MEMORY_LIMIT=$(kubectl get limitrange container-defaults -n sandbox-team -o jsonpath='{.spec.limits[?(@.type=="Container")].default.memory}' 2>/dev/null)

if [[ "$CPU_REQUEST" == "50m" &&
      "$MEMORY_REQUEST" == "64Mi" &&
      "$CPU_LIMIT" == "100m" &&
      "$MEMORY_LIMIT" == "128Mi" ]]; then
    exit 0
else
    echo "LimitRange 'container-defaults' is not correct."
    echo "Found default CPU request: $CPU_REQUEST (expected: 50m)"
    echo "Found default memory request: $MEMORY_REQUEST (expected: 64Mi)"
    echo "Found default CPU limit: $CPU_LIMIT (expected: 100m)"
    echo "Found default memory limit: $MEMORY_LIMIT (expected: 128Mi)"
    exit 1
fi
