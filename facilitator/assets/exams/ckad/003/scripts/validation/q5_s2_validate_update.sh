#!/bin/bash

# Validate that ledger runs the new image
IMAGE=$(kubectl get deployment ledger -n finance -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)

# Every Pod must run the new version and be available
TOTAL=$(kubectl get deployment ledger -n finance -o jsonpath='{.status.replicas}' 2>/dev/null)
UPDATED=$(kubectl get deployment ledger -n finance -o jsonpath='{.status.updatedReplicas}' 2>/dev/null)
AVAILABLE=$(kubectl get deployment ledger -n finance -o jsonpath='{.status.availableReplicas}' 2>/dev/null)

if [[ "$IMAGE" == "nginx:1.27-alpine" &&
      "$TOTAL" == "3" &&
      "$UPDATED" == "3" &&
      "$AVAILABLE" == "3" ]]; then
    exit 0
else
    echo "Deployment 'ledger' is not updated."
    echo "Found image: $IMAGE (expected: nginx:1.27-alpine)"
    echo "Found Pods in total: $TOTAL (expected: 3)"
    echo "Found updated Pods: $UPDATED (expected: 3)"
    echo "Found available Pods: $AVAILABLE (expected: 3)"
    exit 1
fi
