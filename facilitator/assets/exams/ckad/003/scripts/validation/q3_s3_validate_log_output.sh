#!/bin/bash

# Validate that the new Pod is available and that log-tail prints the orders
UPDATED=$(kubectl get deployment orders -n bakery -o jsonpath='{.status.updatedReplicas}' 2>/dev/null)
AVAILABLE=$(kubectl get deployment orders -n bakery -o jsonpath='{.status.availableReplicas}' 2>/dev/null)
LOGS=$(kubectl logs deployment/orders -n bakery -c log-tail --tail=20 2>/dev/null)

if [[ "$UPDATED" == "1" && "$AVAILABLE" == "1" && "$LOGS" == *"order received"* ]]; then
    exit 0
else
    echo "Container 'log-tail' does not print the orders."
    echo "Found updated Pods: $UPDATED (expected: 1)"
    echo "Found available Pods: $AVAILABLE (expected: 1)"
    echo "Found logs: $LOGS (should include 'order received')"
    exit 1
fi
