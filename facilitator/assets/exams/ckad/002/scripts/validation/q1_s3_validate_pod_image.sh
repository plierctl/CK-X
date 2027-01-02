#!/bin/bash

# Validate that the Pod uses the nginx image
IMAGE=$(kubectl get pod nginx-pod -n core-concepts -o jsonpath='{.spec.containers[0].image}' 2>/dev/null)

if [[ "$IMAGE" == "nginx" || "$IMAGE" == "nginx:latest" ]]; then
    exit 0
else
    echo "Pod 'nginx-pod' does not use the correct image."
    echo "Found image: $IMAGE (expected: nginx)"
    exit 1
fi
