#!/bin/bash

# Validate that the ConfigMap is mounted at /etc/app-config

# Find the volume that is mounted at /etc/app-config
VOLUME=$(kubectl get pod config-pod -n pod-configuration -o jsonpath='{.spec.containers[0].volumeMounts[?(@.mountPath=="/etc/app-config")].name}' 2>/dev/null)

# Find out what this volume contains
SOURCE=$(kubectl get pod config-pod -n pod-configuration -o jsonpath="{.spec.volumes[?(@.name==\"$VOLUME\")].configMap.name}" 2>/dev/null)

if [[ "$SOURCE" == "app-config" ]]; then
    exit 0
else
    echo "Pod 'config-pod' does not mount the ConfigMap at /etc/app-config."
    echo "Found ConfigMap: $SOURCE (expected: app-config)"
    exit 1
fi
