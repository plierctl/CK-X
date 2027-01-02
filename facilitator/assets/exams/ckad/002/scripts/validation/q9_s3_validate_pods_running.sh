#!/bin/bash

# Validate that all three replicas run the current version and are available

# If these two numbers differ, Kubernetes has not processed the latest change yet
GENERATION=$(kubectl get deployment broken-deployment -n troubleshooting -o jsonpath='{.metadata.generation}' 2>/dev/null)
OBSERVED_GENERATION=$(kubectl get deployment broken-deployment -n troubleshooting -o jsonpath='{.status.observedGeneration}' 2>/dev/null)

# Get the number of Pods in each state
REPLICAS=$(kubectl get deployment broken-deployment -n troubleshooting -o jsonpath='{.spec.replicas}' 2>/dev/null)
CURRENT=$(kubectl get deployment broken-deployment -n troubleshooting -o jsonpath='{.status.replicas}' 2>/dev/null)
UPDATED=$(kubectl get deployment broken-deployment -n troubleshooting -o jsonpath='{.status.updatedReplicas}' 2>/dev/null)
READY=$(kubectl get deployment broken-deployment -n troubleshooting -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
AVAILABLE=$(kubectl get deployment broken-deployment -n troubleshooting -o jsonpath='{.status.availableReplicas}' 2>/dev/null)

if [[ "$OBSERVED_GENERATION" == "$GENERATION" &&
      "$REPLICAS" == "3" &&
      "$CURRENT" == "3" &&
      "$UPDATED" == "3" &&
      "$READY" == "3" &&
      "$AVAILABLE" == "3" ]]; then
    exit 0
else
    echo "The Deployment is not fully rolled out."
    echo "Found observed generation: $OBSERVED_GENERATION (expected: $GENERATION)"
    echo "Found requested replicas: $REPLICAS (expected: 3)"
    echo "Found current replicas: $CURRENT (expected: 3)"
    echo "Found updated replicas: $UPDATED (expected: 3)"
    echo "Found ready replicas: $READY (expected: 3)"
    echo "Found available replicas: $AVAILABLE (expected: 3)"
    exit 1
fi
