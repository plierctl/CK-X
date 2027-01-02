#!/bin/bash

# Validate that the Deployment runs with the new ServiceAccount
SERVICE_ACCOUNT=$(kubectl get serviceaccount inventory-sa -n audit -o jsonpath='{.metadata.name}' 2>/dev/null)
USED_ACCOUNT=$(kubectl get deployment inventory-reader -n audit -o jsonpath='{.spec.template.spec.serviceAccountName}' 2>/dev/null)

# Every Pod must run the new version and be available
TOTAL=$(kubectl get deployment inventory-reader -n audit -o jsonpath='{.status.replicas}' 2>/dev/null)
UPDATED=$(kubectl get deployment inventory-reader -n audit -o jsonpath='{.status.updatedReplicas}' 2>/dev/null)
AVAILABLE=$(kubectl get deployment inventory-reader -n audit -o jsonpath='{.status.availableReplicas}' 2>/dev/null)

if [[ "$SERVICE_ACCOUNT" == "inventory-sa" &&
      "$USED_ACCOUNT" == "inventory-sa" &&
      "$TOTAL" == "1" &&
      "$UPDATED" == "1" &&
      "$AVAILABLE" == "1" ]]; then
    exit 0
else
    echo "Deployment 'inventory-reader' does not run with the new ServiceAccount."
    echo "Found ServiceAccount: $SERVICE_ACCOUNT (expected: inventory-sa)"
    echo "Found ServiceAccount in the Deployment: $USED_ACCOUNT (expected: inventory-sa)"
    echo "Found Pods in total: $TOTAL (expected: 1)"
    echo "Found updated Pods: $UPDATED (expected: 1)"
    echo "Found available Pods: $AVAILABLE (expected: 1)"
    exit 1
fi
