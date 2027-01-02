#!/bin/bash

# Validate that log-tail uses the same volume as the app
VOLUME=$(kubectl get deployment orders -n bakery -o jsonpath='{.spec.template.spec.initContainers[?(@.name=="log-tail")].volumeMounts[?(@.mountPath=="/var/log/app")].name}' 2>/dev/null)

if [[ "$VOLUME" == "logs" ]]; then
    exit 0
else
    echo "Container 'log-tail' does not mount the log folder of the app."
    echo "Found volume at /var/log/app: $VOLUME (expected: logs)"
    exit 1
fi
