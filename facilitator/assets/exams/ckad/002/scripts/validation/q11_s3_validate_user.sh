#!/bin/bash

# Validate that the container runs as user 1000
CONTAINER_USER=$(kubectl get pod secure-app -n security -o jsonpath='{.spec.containers[0].securityContext.runAsUser}' 2>/dev/null)
POD_USER=$(kubectl get pod secure-app -n security -o jsonpath='{.spec.securityContext.runAsUser}' 2>/dev/null)

# The setting on the container wins. Without one, the setting on the Pod applies.
if [[ "$CONTAINER_USER" == "1000" ]]; then
    exit 0
elif [[ "$CONTAINER_USER" == "" && "$POD_USER" == "1000" ]]; then
    exit 0
else
    echo "Pod 'secure-app' does not run as the correct user."
    echo "Found runAsUser on the container: $CONTAINER_USER (expected: 1000)"
    echo "Found runAsUser on the Pod: $POD_USER (expected: 1000)"
    exit 1
fi
