#!/bin/bash

# Validate that the Ingress exists
if kubectl get ingress api-ingress -n networking &> /dev/null; then
    exit 0
else
    echo "Ingress 'api-ingress' does not exist in the 'networking' namespace."
    exit 1
fi
