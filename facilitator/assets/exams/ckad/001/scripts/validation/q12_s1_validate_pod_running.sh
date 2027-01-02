#!/bin/bash

# Validate that the Pod is running and ready
PHASE=$(kubectl get pod health-pod -n workloads -o jsonpath='{.status.phase}' 2>/dev/null)
READY=$(kubectl get pod health-pod -n workloads -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null)

if [[ "$PHASE" == "Running" &&
      "$READY" == "True" ]]; then
    exit 0
else
    echo "Pod 'health-pod' is not ready."
    echo "Found phase: $PHASE (expected: Running)"
    echo "Found Ready condition: $READY (expected: True)"
    exit 1
fi
