#!/bin/bash

# Validate that the Service answers requests. The request goes through the API server.
RESPONSE=$(kubectl get --raw /api/v1/namespaces/library/services/search:80/proxy/ 2>/dev/null)

if [[ "$RESPONSE" == *"Welcome to nginx"* ]]; then
    exit 0
else
    echo "The Service 'search' does not answer."
    exit 1
fi
