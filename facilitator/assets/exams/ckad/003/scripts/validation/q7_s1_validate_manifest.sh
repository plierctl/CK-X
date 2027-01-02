#!/bin/bash

# Validate that the new manifest only uses APIs that this cluster has
if grep -q "v1beta1" /tmp/exam/q7/fixed.yaml; then
    echo "The manifest still uses a v1beta1 API."
    exit 1
fi

# Ask the cluster to check the file without changing anything
if kubectl apply --dry-run=server -f /tmp/exam/q7/fixed.yaml; then
    exit 0
else
    echo "The cluster does not accept /tmp/exam/q7/fixed.yaml."
    exit 1
fi
