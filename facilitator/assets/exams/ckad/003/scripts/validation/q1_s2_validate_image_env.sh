#!/bin/bash

# Validate that the image sets APP_VERSION
IMAGE_ENV=$(docker image inspect orchard-web:2.0 --format '{{.Config.Env}}' 2>/dev/null)

if [[ "$IMAGE_ENV" == *"APP_VERSION=2.0"* ]]; then
    exit 0
else
    echo "Image 'orchard-web:2.0' does not set the environment variable."
    echo "Found variables: $IMAGE_ENV (should include APP_VERSION=2.0)"
    exit 1
fi
