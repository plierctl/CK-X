#!/bin/bash

# Validate that log-tail starts before the app and keeps running.
# A sidecar is an init container that is allowed to keep running.
IMAGE=$(kubectl get deployment orders -n bakery -o jsonpath='{.spec.template.spec.initContainers[?(@.name=="log-tail")].image}' 2>/dev/null)
RESTART_POLICY=$(kubectl get deployment orders -n bakery -o jsonpath='{.spec.template.spec.initContainers[?(@.name=="log-tail")].restartPolicy}' 2>/dev/null)

if [[ "$IMAGE" == "busybox:1.36" &&
      "$RESTART_POLICY" == "Always" ]]; then
    exit 0
else
    echo "Container 'log-tail' is not configured as a sidecar."
    echo "Found image: $IMAGE (expected: busybox:1.36)"
    echo "Found restartPolicy: $RESTART_POLICY (expected: Always)"
    exit 1
fi
