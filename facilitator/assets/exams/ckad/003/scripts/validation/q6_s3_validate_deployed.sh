#!/bin/bash

# Validate that the production version is running
SERVICE=$(kubectl get service prod-catalog -n catalog-prod -o jsonpath='{.metadata.name}' 2>/dev/null)
IMAGE=$(kubectl get deployment prod-catalog -n catalog-prod -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)

# Every Pod must run the new version and be available
TOTAL=$(kubectl get deployment prod-catalog -n catalog-prod -o jsonpath='{.status.replicas}' 2>/dev/null)
UPDATED=$(kubectl get deployment prod-catalog -n catalog-prod -o jsonpath='{.status.updatedReplicas}' 2>/dev/null)
AVAILABLE=$(kubectl get deployment prod-catalog -n catalog-prod -o jsonpath='{.status.availableReplicas}' 2>/dev/null)

if [[ "$SERVICE" == "prod-catalog" &&
      "$IMAGE" == "nginx:1.27-alpine" &&
      "$TOTAL" == "3" &&
      "$UPDATED" == "3" &&
      "$AVAILABLE" == "3" ]]; then
    exit 0
else
    echo "The production version is not running correctly."
    echo "Found Service: $SERVICE (expected: prod-catalog)"
    echo "Found image: $IMAGE (expected: nginx:1.27-alpine)"
    echo "Found Pods in total: $TOTAL (expected: 3)"
    echo "Found updated Pods: $UPDATED (expected: 3)"
    echo "Found available Pods: $AVAILABLE (expected: 3)"
    exit 1
fi
