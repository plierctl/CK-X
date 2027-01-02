#!/bin/bash

# Validate that the ServiceAccount can do what the application needs
ACCOUNT="system:serviceaccount:audit:inventory-sa"

# Ask the cluster what the ServiceAccount is allowed to do. The answer is yes or no.
GET_PODS=$(kubectl auth can-i get pods -n audit --as=$ACCOUNT 2>/dev/null)
LIST_PODS=$(kubectl auth can-i list pods -n audit --as=$ACCOUNT 2>/dev/null)
GET_CONFIGMAPS=$(kubectl auth can-i get configmaps -n audit --as=$ACCOUNT 2>/dev/null)

if [[ "$GET_PODS" == "yes" &&
      "$LIST_PODS" == "yes" &&
      "$GET_CONFIGMAPS" == "yes" ]]; then
    exit 0
else
    echo "The ServiceAccount does not have the permissions it needs."
    echo "Can get pods -n audit: $GET_PODS (expected: yes)"
    echo "Can list pods -n audit: $LIST_PODS (expected: yes)"
    echo "Can get configmaps -n audit: $GET_CONFIGMAPS (expected: yes)"
    exit 1
fi
