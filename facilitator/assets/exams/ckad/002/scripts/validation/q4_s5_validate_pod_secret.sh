#!/bin/bash

# Validate that the Secret is mounted at /etc/app-secret

# Find the volume that is mounted at /etc/app-secret
VOLUME=$(kubectl get pod app-pod -n configuration -o jsonpath='{.spec.containers[0].volumeMounts[?(@.mountPath=="/etc/app-secret")].name}' 2>/dev/null)

# Find out what this volume contains
SOURCE=$(kubectl get pod app-pod -n configuration -o jsonpath="{.spec.volumes[?(@.name==\"$VOLUME\")].secret.secretName}" 2>/dev/null)

if [[ "$SOURCE" == "app-secret" ]]; then
    exit 0
else
    echo "Pod 'app-pod' does not mount the Secret at /etc/app-secret."
    echo "Found Secret: $SOURCE (expected: app-secret)"
    exit 1
fi
