#!/bin/bash

# Validate the ports of the Service
PORT=$(kubectl get service public-web -n networking -o jsonpath='{.spec.ports[*].port}' 2>/dev/null)
TARGET_PORT=$(kubectl get service public-web -n networking -o jsonpath='{.spec.ports[*].targetPort}' 2>/dev/null)
NODE_PORT=$(kubectl get service public-web -n networking -o jsonpath='{.spec.ports[*].nodePort}' 2>/dev/null)

if [[ "$PORT" == "80" &&
      "$TARGET_PORT" == "8080" &&
      "$NODE_PORT" == "30080" ]]; then
    exit 0
else
    echo "The ports of Service 'public-web' are not correct."
    echo "Found port: $PORT (expected: 80)"
    echo "Found targetPort: $TARGET_PORT (expected: 8080)"
    echo "Found nodePort: $NODE_PORT (expected: 30080)"
    exit 1
fi
