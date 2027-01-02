#!/bin/bash

# Validate that the ClusterRoleBinding gives the ClusterRole pod-reader to the user jane
ROLE_KIND=$(kubectl get clusterrolebinding read-pods -o jsonpath='{.roleRef.kind}' 2>/dev/null)
ROLE_NAME=$(kubectl get clusterrolebinding read-pods -o jsonpath='{.roleRef.name}' 2>/dev/null)
USER_NAME=$(kubectl get clusterrolebinding read-pods -o jsonpath='{.subjects[?(@.kind=="User")].name}' 2>/dev/null)

if [[ "$ROLE_KIND" == "ClusterRole" &&
      "$ROLE_NAME" == "pod-reader" &&
      "$USER_NAME" == "jane" ]]; then
    exit 0
else
    echo "ClusterRoleBinding 'read-pods' is not correct."
    echo "Found kind of role: $ROLE_KIND (expected: ClusterRole)"
    echo "Found name of role: $ROLE_NAME (expected: pod-reader)"
    echo "Found user: $USER_NAME (expected: jane)"
    exit 1
fi
