#!/bin/bash

# Validate that the NetworkPolicies recognise the frontend Pod
ROLE=$(kubectl get pod frontend -n clinic -o jsonpath='{.metadata.labels.role}' 2>/dev/null)

if [[ "$ROLE" == "frontend" ]]; then
    exit 0
else
    echo "Pod 'frontend' does not have the correct label."
    echo "Found label role: $ROLE (expected: frontend)"
    exit 1
fi
