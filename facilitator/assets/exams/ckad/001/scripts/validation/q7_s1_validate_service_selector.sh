#!/bin/bash

# Validate that the Service sends traffic to the ready Pods of web-app
PODS=$(kubectl get endpointslices -n troubleshooting -l kubernetes.io/service-name=web-service -o jsonpath='{.items[*].endpoints[?(@.conditions.ready==true)].targetRef.name}' 2>/dev/null)

if [[ "$PODS" == *"web-app"* ]]; then
    exit 0
else
    echo "Service 'web-service' does not send traffic to the 'web-app' Pods."
    echo "Found Pods behind the Service: $PODS (should include web-app)"
    exit 1
fi
