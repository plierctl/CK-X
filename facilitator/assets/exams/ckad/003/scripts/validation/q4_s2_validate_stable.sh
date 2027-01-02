#!/bin/bash

# Validate that the stable version runs the other four Pods
IMAGE=$(kubectl get deployment storefront-stable -n market -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)

# Every Pod must run the new version and be available
TOTAL=$(kubectl get deployment storefront-stable -n market -o jsonpath='{.status.replicas}' 2>/dev/null)
UPDATED=$(kubectl get deployment storefront-stable -n market -o jsonpath='{.status.updatedReplicas}' 2>/dev/null)
AVAILABLE=$(kubectl get deployment storefront-stable -n market -o jsonpath='{.status.availableReplicas}' 2>/dev/null)

if [[ "$IMAGE" == "nginx:1.26-alpine" &&
      "$TOTAL" == "4" &&
      "$UPDATED" == "4" &&
      "$AVAILABLE" == "4" ]]; then
    exit 0
else
    echo "The stable version is not configured correctly."
    echo "Found image: $IMAGE (expected: nginx:1.26-alpine)"
    echo "Found Pods in total: $TOTAL (expected: 4)"
    echo "Found updated Pods: $UPDATED (expected: 4)"
    echo "Found available Pods: $AVAILABLE (expected: 4)"
    exit 1
fi
