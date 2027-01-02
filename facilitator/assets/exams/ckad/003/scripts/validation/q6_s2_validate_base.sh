#!/bin/bash

# Validate that the overlay builds on the base, and that the base was not changed
if ! grep -rq "../../base" /tmp/exam/q6/overlays/prod 2>/dev/null; then
    echo "The overlay does not use ../../base."
    exit 1
fi

BASE=$(kubectl kustomize /tmp/exam/q6/base 2>/dev/null)

if [[ "$BASE" == *"replicas: 1"* && "$BASE" == *"image: nginx:1.26-alpine"* ]]; then
    exit 0
else
    echo "The base was changed."
    echo "Expected replicas: 1, image: nginx:1.26-alpine"
    echo "Found base:"
    echo "$BASE"
    exit 1
fi
