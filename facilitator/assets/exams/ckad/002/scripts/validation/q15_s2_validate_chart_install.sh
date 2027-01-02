#!/bin/bash

# Validate that the nginx chart from Bitnami is installed and running
REPOSITORIES=$(helm repo list 2>/dev/null)
STATUS=$(helm status nginx-release -n helm-basics 2>/dev/null)
AVAILABLE=$(kubectl get deployments -n helm-basics -l app.kubernetes.io/instance=nginx-release -o jsonpath='{.items[*].status.availableReplicas}' 2>/dev/null)

if [[ "$REPOSITORIES" == *"https://charts.bitnami.com/bitnami"* &&
      "$STATUS" == *"STATUS: deployed"* &&
      "$AVAILABLE" == "1" ]]; then
    exit 0
else
    echo "The release 'nginx-release' is not installed correctly."
    echo "Found repositories: $REPOSITORIES (should include https://charts.bitnami.com/bitnami)"
    echo "Found available replicas: $AVAILABLE (expected: 1)"
    echo "Found release (should include 'STATUS: deployed'):"
    echo "$STATUS"
    exit 1
fi
