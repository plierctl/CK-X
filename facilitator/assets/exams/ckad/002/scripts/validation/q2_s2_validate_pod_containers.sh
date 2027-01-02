#!/bin/bash

# Validate that the Pod has exactly the two requested containers. Their order does not matter.
CONTAINERS=$(kubectl get pod multi-container-pod -n multi-container -o jsonpath='{.spec.containers[*].name}' 2>/dev/null)

if [[ "$CONTAINERS" == "main-container sidecar-container" ||
      "$CONTAINERS" == "sidecar-container main-container" ]]; then
    exit 0
else
    echo "Pod 'multi-container-pod' does not have the correct containers."
    echo "Found: $CONTAINERS (expected: main-container sidecar-container)"
    exit 1
fi
