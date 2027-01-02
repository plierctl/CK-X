#!/bin/bash

# Validate that the ServiceAccount can do nothing else.
# It must be able to list Pods: without any access at all there is nothing to limit yet.
ACCOUNT="system:serviceaccount:audit:inventory-sa"

# Ask the cluster what the ServiceAccount is allowed to do. The answer is yes or no.
LIST_PODS=$(kubectl auth can-i list pods -n audit --as=$ACCOUNT 2>/dev/null)
CREATE_PODS=$(kubectl auth can-i create pods -n audit --as=$ACCOUNT 2>/dev/null)
DELETE_PODS=$(kubectl auth can-i delete pods -n audit --as=$ACCOUNT 2>/dev/null)
LIST_CONFIGMAPS=$(kubectl auth can-i list configmaps -n audit --as=$ACCOUNT 2>/dev/null)
UPDATE_CONFIGMAPS=$(kubectl auth can-i update configmaps -n audit --as=$ACCOUNT 2>/dev/null)
GET_SECRETS=$(kubectl auth can-i get secrets -n audit --as=$ACCOUNT 2>/dev/null)
OTHER_NAMESPACE=$(kubectl auth can-i list pods -n default --as=$ACCOUNT 2>/dev/null)

if [[ "$LIST_PODS" == "yes" &&
      "$CREATE_PODS" == "no" &&
      "$DELETE_PODS" == "no" &&
      "$LIST_CONFIGMAPS" == "no" &&
      "$UPDATE_CONFIGMAPS" == "no" &&
      "$GET_SECRETS" == "no" &&
      "$OTHER_NAMESPACE" == "no" ]]; then
    exit 0
else
    echo "The ServiceAccount does not have exactly the permissions it needs."
    echo "Can list pods -n audit: $LIST_PODS (expected: yes)"
    echo "Can create pods -n audit: $CREATE_PODS (expected: no)"
    echo "Can delete pods -n audit: $DELETE_PODS (expected: no)"
    echo "Can list configmaps -n audit: $LIST_CONFIGMAPS (expected: no)"
    echo "Can update configmaps -n audit: $UPDATE_CONFIGMAPS (expected: no)"
    echo "Can get secrets -n audit: $GET_SECRETS (expected: no)"
    echo "Can list pods -n default: $OTHER_NAMESPACE (expected: no)"
    exit 1
fi
