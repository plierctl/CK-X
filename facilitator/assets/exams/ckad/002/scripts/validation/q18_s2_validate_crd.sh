#!/bin/bash

# Validate the names, the version and the required fields of the CRD
GROUP=$(kubectl get crd applications.training.ckad.io -o jsonpath='{.spec.group}' 2>/dev/null)
KIND=$(kubectl get crd applications.training.ckad.io -o jsonpath='{.spec.names.kind}' 2>/dev/null)
SCOPE=$(kubectl get crd applications.training.ckad.io -o jsonpath='{.spec.scope}' 2>/dev/null)

# Get the schema of version v1
IMAGE_TYPE=$(kubectl get crd applications.training.ckad.io -o jsonpath='{.spec.versions[?(@.name=="v1")].schema.openAPIV3Schema.properties.spec.properties.image.type}' 2>/dev/null)
REPLICAS_TYPE=$(kubectl get crd applications.training.ckad.io -o jsonpath='{.spec.versions[?(@.name=="v1")].schema.openAPIV3Schema.properties.spec.properties.replicas.type}' 2>/dev/null)
REQUIRED=$(kubectl get crd applications.training.ckad.io -o jsonpath='{.spec.versions[?(@.name=="v1")].schema.openAPIV3Schema.properties.spec.required[*]}' 2>/dev/null)

if [[ "$GROUP" == "training.ckad.io" &&
      "$KIND" == "Application" &&
      "$SCOPE" == "Namespaced" &&
      "$IMAGE_TYPE" == "string" &&
      "$REPLICAS_TYPE" == "integer" &&
      "$REQUIRED" == *"image"* &&
      "$REQUIRED" == *"replicas"* ]]; then
    exit 0
else
    echo "CRD 'applications.training.ckad.io' is not correct."
    echo "Found group: $GROUP (expected: training.ckad.io)"
    echo "Found kind: $KIND (expected: Application)"
    echo "Found scope: $SCOPE (expected: Namespaced)"
    echo "Found type of spec.image: $IMAGE_TYPE (expected: string)"
    echo "Found type of spec.replicas: $REPLICAS_TYPE (expected: integer)"
    echo "Found required fields: $REQUIRED (should include image and replicas)"
    exit 1
fi
