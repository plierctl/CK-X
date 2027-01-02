#!/bin/bash

# Validate that the NetworkPolicies recognise the db Pod
ROLE=$(kubectl get pod db -n clinic -o jsonpath='{.metadata.labels.role}' 2>/dev/null)

if [[ "$ROLE" == "db" ]]; then
    exit 0
else
    echo "Pod 'db' does not have the correct label."
    echo "Found label role: $ROLE (expected: db)"
    exit 1
fi
