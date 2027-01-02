#!/bin/bash

# Validate that invoice is back on its last working revision
IMAGE=$(kubectl get deployment invoice -n finance -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)

# Every Pod must run the new version and be available
TOTAL=$(kubectl get deployment invoice -n finance -o jsonpath='{.status.replicas}' 2>/dev/null)
UPDATED=$(kubectl get deployment invoice -n finance -o jsonpath='{.status.updatedReplicas}' 2>/dev/null)
AVAILABLE=$(kubectl get deployment invoice -n finance -o jsonpath='{.status.availableReplicas}' 2>/dev/null)

if [[ "$IMAGE" == "nginx:1.26-alpine" &&
      "$TOTAL" == "2" &&
      "$UPDATED" == "2" &&
      "$AVAILABLE" == "2" ]]; then
    exit 0
else
    echo "Deployment 'invoice' is not on its last working revision."
    echo "Found image: $IMAGE (expected: nginx:1.26-alpine)"
    echo "Found Pods in total: $TOTAL (expected: 2)"
    echo "Found updated Pods: $UPDATED (expected: 2)"
    echo "Found available Pods: $AVAILABLE (expected: 2)"
    exit 1
fi
