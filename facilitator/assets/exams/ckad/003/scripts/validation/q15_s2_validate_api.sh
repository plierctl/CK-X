#!/bin/bash

# Validate that the NetworkPolicies recognise the api Pod
ROLE=$(kubectl get pod api -n clinic -o jsonpath='{.metadata.labels.role}' 2>/dev/null)

if [[ "$ROLE" == "api" ]]; then
    exit 0
else
    echo "Pod 'api' does not have the correct label."
    echo "Found label role: $ROLE (expected: api)"
    exit 1
fi
