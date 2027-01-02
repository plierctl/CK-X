#!/bin/bash

# Validate that the container runs as user 10001
CONTAINER_USER=$(kubectl get deployment gateway -n edge -o jsonpath='{.spec.template.spec.containers[0].securityContext.runAsUser}' 2>/dev/null)
POD_USER=$(kubectl get deployment gateway -n edge -o jsonpath='{.spec.template.spec.securityContext.runAsUser}' 2>/dev/null)

# The setting on the container wins. Without one, the setting on the Pod applies.
if [[ "$CONTAINER_USER" == "10001" ]]; then
    exit 0
elif [[ "$CONTAINER_USER" == "" && "$POD_USER" == "10001" ]]; then
    exit 0
else
    echo "Deployment 'gateway' does not run as the correct user."
    echo "Found runAsUser on the container: $CONTAINER_USER (expected: 10001)"
    echo "Found runAsUser on the Pod: $POD_USER (expected: 10001)"
    exit 1
fi
