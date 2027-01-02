#!/bin/bash

# Validate that both containers mount log-volume at /var/shared-logs

# Get the name of the volume that each container mounts there
MAIN_VOLUME=$(kubectl get pod multi-container-pod -n multi-container -o jsonpath='{.spec.containers[?(@.name=="main-container")].volumeMounts[?(@.mountPath=="/var/shared-logs")].name}' 2>/dev/null)
SIDECAR_VOLUME=$(kubectl get pod multi-container-pod -n multi-container -o jsonpath='{.spec.containers[?(@.name=="sidecar-container")].volumeMounts[?(@.mountPath=="/var/shared-logs")].name}' 2>/dev/null)

# The sidecar writes the log, so its mount must not be read-only
SIDECAR_READONLY=$(kubectl get pod multi-container-pod -n multi-container -o jsonpath='{.spec.containers[?(@.name=="sidecar-container")].volumeMounts[?(@.mountPath=="/var/shared-logs")].readOnly}' 2>/dev/null)

# With a subPath, the containers could see different folders of the volume
SUBPATHS=$(kubectl get pod multi-container-pod -n multi-container -o jsonpath='{.spec.containers[*].volumeMounts[?(@.mountPath=="/var/shared-logs")].subPath}' 2>/dev/null)

if [[ "$MAIN_VOLUME" == "log-volume" &&
      "$SIDECAR_VOLUME" == "log-volume" &&
      "$SIDECAR_READONLY" != "true" &&
      "$SUBPATHS" == "" ]]; then
    exit 0
else
    echo "The shared volume is not configured correctly."
    echo "Found volume in main-container: $MAIN_VOLUME (expected: log-volume)"
    echo "Found volume in sidecar-container: $SIDECAR_VOLUME (expected: log-volume)"
    echo "Found readOnly in sidecar-container: $SIDECAR_READONLY (expected: not true)"
    echo "Found subPath: $SUBPATHS (expected: none)"
    exit 1
fi
