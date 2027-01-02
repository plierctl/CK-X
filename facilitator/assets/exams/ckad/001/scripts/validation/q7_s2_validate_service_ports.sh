#!/bin/bash

# Validate that the Service forwards to the port that the Pods use
PORT=$(kubectl get service web-service -n troubleshooting -o jsonpath='{.spec.ports[*].port}' 2>/dev/null)
TARGET_PORT=$(kubectl get service web-service -n troubleshooting -o jsonpath='{.spec.ports[*].targetPort}' 2>/dev/null)

if [[ "$PORT" == "80" &&
      "$TARGET_PORT" == "80" ]]; then
    exit 0
else
    echo "The ports of Service 'web-service' are not correct."
    echo "Found port: $PORT (expected: 80)"
    echo "Found targetPort: $TARGET_PORT (expected: 80)"
    exit 1
fi
