#!/bin/bash

# Validate that a NetworkPolicy applies to the secure-db Pod (app=db)
POLICIES=$(kubectl get networkpolicy -n networking -o jsonpath='{.items[?(@.spec.podSelector.matchLabels.app=="db")].metadata.name}' 2>/dev/null)

if [[ "$POLICIES" != "" ]]; then
    exit 0
else
    echo "No NetworkPolicy in the 'networking' namespace applies to Pods with the label app=db."
    exit 1
fi
