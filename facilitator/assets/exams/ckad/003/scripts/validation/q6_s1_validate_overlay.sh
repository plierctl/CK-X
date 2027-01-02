#!/bin/bash

# Validate that the overlay produces the production settings
OUTPUT=$(kubectl kustomize /tmp/exam/q6/overlays/prod 2>/dev/null)

if [[ "$OUTPUT" == *"name: prod-catalog"* &&
      "$OUTPUT" == *"namespace: catalog-prod"* &&
      "$OUTPUT" == *"replicas: 3"* &&
      "$OUTPUT" == *"image: nginx:1.27-alpine"* ]]; then
    exit 0
else
    echo "The overlay does not produce the correct settings."
    echo "Expected name: prod-catalog, namespace: catalog-prod, replicas: 3, image: nginx:1.27-alpine"
    echo "Found output:"
    echo "$OUTPUT"
    exit 1
fi
