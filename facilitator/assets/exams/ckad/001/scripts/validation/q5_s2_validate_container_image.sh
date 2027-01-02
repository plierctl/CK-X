#!/bin/bash

# Validate that the deployment is available with an nginx image
IMAGE=$(kubectl get deployment broken-app -n troubleshooting -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)
AVAILABLE=$(kubectl get deployment broken-app -n troubleshooting -o jsonpath='{.status.conditions[?(@.type=="Available")].status}' 2>/dev/null)

# Any tag of nginx is fine, as long as the image exists
if [[ ("$IMAGE" == "nginx" || "$IMAGE" == "nginx:"*) && "$AVAILABLE" == "True" ]]; then
    exit 0
else
    echo "Deployment 'broken-app' is not fixed."
    echo "Found image: $IMAGE (expected: nginx)"
    echo "Found Available condition: $AVAILABLE (expected: True)"
    exit 1
fi
