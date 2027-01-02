#!/bin/bash

# Validate that the Pod is ready
IMAGE=$(kubectl get pod reporter -n reports -o jsonpath='{.spec.containers[0].image}' 2>/dev/null)
READY=$(kubectl get pod reporter -n reports -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null)

if [[ "$IMAGE" == "busybox:1.36" &&
      "$READY" == "True" ]]; then
    exit 0
else
    echo "Pod 'reporter' is not ready."
    echo "Found image: $IMAGE (expected: busybox:1.36)"
    echo "Found Ready condition: $READY (expected: True)"
    exit 1
fi
