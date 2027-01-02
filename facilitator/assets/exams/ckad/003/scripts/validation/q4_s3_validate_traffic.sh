#!/bin/bash

# Validate that the Service sends traffic to both versions

# List the Pods that receive traffic from the Service
PODS=$(kubectl get endpointslices -n market -l kubernetes.io/service-name=storefront -o jsonpath='{.items[*].endpoints[?(@.conditions.ready==true)].targetRef.name}' 2>/dev/null)

# Count the Pods of each version
STABLE=$(echo "$PODS" | grep -o "storefront-stable" | wc -l)
CANARY=$(echo "$PODS" | grep -o "storefront-canary" | wc -l)

if [[ "$STABLE" -eq 4 && "$CANARY" -eq 1 ]]; then
    exit 0
else
    echo "The Service 'storefront' does not send traffic to the correct Pods."
    echo "Found stable Pods: $STABLE (expected: 4)"
    echo "Found canary Pods: $CANARY (expected: 1)"
    exit 1
fi
