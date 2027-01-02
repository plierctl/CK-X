#!/bin/bash

# Validate the type and the node port of the Service
TYPE=$(kubectl get service public-web -n networking -o jsonpath='{.spec.type}' 2>/dev/null)
NODE_PORT=$(kubectl get service public-web -n networking -o jsonpath='{.spec.ports[*].nodePort}' 2>/dev/null)

if [[ "$TYPE" == "NodePort" &&
      "$NODE_PORT" == "30080" ]]; then
    exit 0
else
    echo "Service 'public-web' is not correct."
    echo "Found type: $TYPE (expected: NodePort)"
    echo "Found nodePort: $NODE_PORT (expected: 30080)"
    exit 1
fi
