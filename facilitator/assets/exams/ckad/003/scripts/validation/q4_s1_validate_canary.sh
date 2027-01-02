#!/bin/bash

# Validate that the canary runs one Pod of the new version
IMAGE=$(kubectl get deployment storefront-canary -n market -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)
APP_LABEL=$(kubectl get deployment storefront-canary -n market -o jsonpath='{.spec.template.metadata.labels.app}' 2>/dev/null)
TRACK_LABEL=$(kubectl get deployment storefront-canary -n market -o jsonpath='{.spec.template.metadata.labels.track}' 2>/dev/null)

# Every Pod must run the new version and be available
TOTAL=$(kubectl get deployment storefront-canary -n market -o jsonpath='{.status.replicas}' 2>/dev/null)
UPDATED=$(kubectl get deployment storefront-canary -n market -o jsonpath='{.status.updatedReplicas}' 2>/dev/null)
AVAILABLE=$(kubectl get deployment storefront-canary -n market -o jsonpath='{.status.availableReplicas}' 2>/dev/null)

if [[ "$IMAGE" == "nginx:1.27-alpine" &&
      "$APP_LABEL" == "storefront" &&
      "$TRACK_LABEL" == "canary" &&
      "$TOTAL" == "1" &&
      "$UPDATED" == "1" &&
      "$AVAILABLE" == "1" ]]; then
    exit 0
else
    echo "The canary is not configured correctly."
    echo "Found image: $IMAGE (expected: nginx:1.27-alpine)"
    echo "Found label app: $APP_LABEL (expected: storefront)"
    echo "Found label track: $TRACK_LABEL (expected: canary)"
    echo "Found Pods in total: $TOTAL (expected: 1)"
    echo "Found updated Pods: $UPDATED (expected: 1)"
    echo "Found available Pods: $AVAILABLE (expected: 1)"
    exit 1
fi
