#!/bin/bash

# Validate that the Ingress only serves the host api.example.com
HOSTS=$(kubectl get ingress api-ingress -n networking -o jsonpath='{.spec.rules[*].host}' 2>/dev/null)

if [[ "$HOSTS" == "api.example.com" ]]; then
    exit 0
else
    echo "Ingress 'api-ingress' does not have the correct host."
    echo "Found hosts: $HOSTS (expected: api.example.com)"
    exit 1
fi
