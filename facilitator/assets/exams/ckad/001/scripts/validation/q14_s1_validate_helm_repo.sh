#!/bin/bash

# Validate that the Bitnami repository is added to Helm
REPOSITORIES=$(helm repo list 2>/dev/null)

if [[ "$REPOSITORIES" == *"https://charts.bitnami.com/bitnami"* ]]; then
    exit 0
else
    echo "The Bitnami repository is not added to Helm."
    echo "Found repositories: $REPOSITORIES (should include https://charts.bitnami.com/bitnami)"
    exit 1
fi
