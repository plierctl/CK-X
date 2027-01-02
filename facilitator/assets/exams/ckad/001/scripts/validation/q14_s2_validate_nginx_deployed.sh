#!/bin/bash

# Validate that the nginx chart is installed in the namespace web with 2 replicas

# The release can have any name, so find its resources by the label that the chart adds
RELEASES=$(helm list -n web --short 2>/dev/null)
REPLICAS=$(kubectl get deployments -n web -l app.kubernetes.io/name=nginx -o jsonpath='{.items[*].spec.replicas}' 2>/dev/null)
AVAILABLE=$(kubectl get deployments -n web -l app.kubernetes.io/name=nginx -o jsonpath='{.items[*].status.availableReplicas}' 2>/dev/null)
SERVICE=$(kubectl get services -n web -l app.kubernetes.io/name=nginx -o jsonpath='{.items[*].metadata.name}' 2>/dev/null)

if [[ "$RELEASES" != "" &&
      "$REPLICAS" == "2" &&
      "$AVAILABLE" == "2" &&
      "$SERVICE" != "" ]]; then
    exit 0
else
    echo "The nginx chart is not installed correctly."
    echo "Found Helm releases: $RELEASES (expected: one release)"
    echo "Found replicas: $REPLICAS (expected: 2)"
    echo "Found available replicas: $AVAILABLE (expected: 2)"
    echo "Found Service: $SERVICE (expected: one Service)"
    exit 1
fi
