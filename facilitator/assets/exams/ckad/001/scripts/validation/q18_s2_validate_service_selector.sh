#!/bin/bash

# Validate that the Service sends traffic to the ready Pods of web-frontend
PODS=$(kubectl get endpointslices -n networking -l kubernetes.io/service-name=public-web -o jsonpath='{.items[*].endpoints[?(@.conditions.ready==true)].targetRef.name}' 2>/dev/null)

if [[ "$PODS" == *"web-frontend"* ]]; then
    exit 0
else
    echo "Service 'public-web' does not send traffic to the 'web-frontend' Pods."
    echo "Found Pods behind the Service: $PODS (should include web-frontend)"
    exit 1
fi
