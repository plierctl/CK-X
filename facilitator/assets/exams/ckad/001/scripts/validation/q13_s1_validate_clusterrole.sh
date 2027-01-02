#!/bin/bash

# Validate that the ClusterRole allows get, watch and list on Pods, and nothing else
RESOURCES=$(kubectl get clusterrole pod-reader -o jsonpath='{.rules[*].resources[*]}' 2>/dev/null)
VERBS=$(kubectl get clusterrole pod-reader -o jsonpath='{.rules[*].verbs[*]}' 2>/dev/null)
VERB_COUNT=$(echo $VERBS | wc -w)

# The verbs can be in any order
if [[ "$RESOURCES" == "pods" &&
      "$VERBS" == *"get"* &&
      "$VERBS" == *"watch"* &&
      "$VERBS" == *"list"* &&
      "$VERB_COUNT" -eq 3 ]]; then
    exit 0
else
    echo "ClusterRole 'pod-reader' does not have the correct permissions."
    echo "Found resources: $RESOURCES (expected: only pods)"
    echo "Found verbs: $VERBS (expected: only get, watch and list)"
    exit 1
fi
