#!/bin/bash

# Validate that the search Pods are ready
IMAGE=$(kubectl get deployment search -n library -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)

# Every Pod must run the new version and be available
TOTAL=$(kubectl get deployment search -n library -o jsonpath='{.status.replicas}' 2>/dev/null)
UPDATED=$(kubectl get deployment search -n library -o jsonpath='{.status.updatedReplicas}' 2>/dev/null)
AVAILABLE=$(kubectl get deployment search -n library -o jsonpath='{.status.availableReplicas}' 2>/dev/null)

if [[ "$IMAGE" == "nginx:1.26-alpine" &&
      "$TOTAL" == "2" &&
      "$UPDATED" == "2" &&
      "$AVAILABLE" == "2" ]]; then
    exit 0
else
    echo "Deployment 'search' is not ready."
    echo "Found image: $IMAGE (expected: nginx:1.26-alpine)"
    echo "Found Pods in total: $TOTAL (expected: 2)"
    echo "Found updated Pods: $UPDATED (expected: 2)"
    echo "Found available Pods: $AVAILABLE (expected: 2)"
    exit 1
fi
