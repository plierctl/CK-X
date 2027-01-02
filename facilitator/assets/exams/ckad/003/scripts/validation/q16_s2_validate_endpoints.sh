#!/bin/bash

# Validate that the Service sends traffic to both Pods on the port the application uses
PODS=$(kubectl get endpointslices -n library -l kubernetes.io/service-name=search -o jsonpath='{.items[*].endpoints[?(@.conditions.ready==true)].targetRef.name}' 2>/dev/null)
PORT=$(kubectl get endpointslices -n library -l kubernetes.io/service-name=search -o jsonpath='{.items[*].ports[*].port}' 2>/dev/null)
POD_COUNT=$(echo $PODS | wc -w)

if [[ "$POD_COUNT" -eq 2 && "$PORT" == "80" ]]; then
    exit 0
else
    echo "The Service 'search' does not send traffic to the correct Pods and port."
    echo "Found ready Pods: $POD_COUNT (expected: 2)"
    echo "Found port: $PORT (expected: 80)"
    exit 1
fi
