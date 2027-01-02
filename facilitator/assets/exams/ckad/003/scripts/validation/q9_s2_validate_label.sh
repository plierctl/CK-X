#!/bin/bash

# Validate that only the failing worker is in quarantine
PODS=$(kubectl get pods -n imports -l quarantine=true -o jsonpath='{.items[*].metadata.name}' 2>/dev/null)

if [[ "$PODS" == "worker-c" ]]; then
    exit 0
else
    echo "The wrong Pods have the label quarantine=true."
    echo "Found Pods: $PODS (expected: worker-c)"
    exit 1
fi
