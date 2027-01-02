#!/bin/bash

# Validate that spec.source and spec.destination are required strings
SOURCE_TYPE=$(kubectl get crd backups.data.example.com -o jsonpath='{.spec.versions[?(@.name=="v1alpha1")].schema.openAPIV3Schema.properties.spec.properties.source.type}' 2>/dev/null)
DESTINATION_TYPE=$(kubectl get crd backups.data.example.com -o jsonpath='{.spec.versions[?(@.name=="v1alpha1")].schema.openAPIV3Schema.properties.spec.properties.destination.type}' 2>/dev/null)
REQUIRED=$(kubectl get crd backups.data.example.com -o jsonpath='{.spec.versions[?(@.name=="v1alpha1")].schema.openAPIV3Schema.properties.spec.required[*]}' 2>/dev/null)

if [[ "$SOURCE_TYPE" == "string" &&
      "$DESTINATION_TYPE" == "string" &&
      "$REQUIRED" == *"source"* &&
      "$REQUIRED" == *"destination"* ]]; then
    exit 0
else
    echo "The schema of CRD 'backups.data.example.com' is not correct."
    echo "Found type of spec.source: $SOURCE_TYPE (expected: string)"
    echo "Found type of spec.destination: $DESTINATION_TYPE (expected: string)"
    echo "Found required fields: $REQUIRED (should include source and destination)"
    exit 1
fi
