#!/bin/bash

# Validate that the Deployment uses the image nginx:1.19
IMAGE=$(kubectl get deployment broken-deployment -n troubleshooting -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)

if [[ "$IMAGE" == "nginx:1.19" ]]; then
    exit 0
else
    echo "Deployment 'broken-deployment' does not use the correct image."
    echo "Found image: $IMAGE (expected: nginx:1.19)"
    exit 1
fi
