#!/bin/bash

# Validate that a NetworkPolicy applies to the secure-db Pod (app=db).
# An empty podSelector applies to every Pod, so it counts too.
POLICIES=$(kubectl get networkpolicy -n networking -o json 2>/dev/null |
    jq -r '.items[] | select(.spec.podSelector == {} or .spec.podSelector.matchLabels == {"app": "db"}) | .metadata.name')

if [[ -n "$POLICIES" ]]; then
    exit 0
else
    echo "No NetworkPolicy in the 'networking' namespace applies to Pods with the label app=db."
    exit 1
fi
