#!/bin/bash

# Validate that the container runs the image, and that port 80 is published on port 8080
STATUS=$(docker container inspect my-web --format '{{.State.Status}}' 2>/dev/null)
IMAGE=$(docker container inspect my-web --format '{{.Config.Image}}' 2>/dev/null)
PORT=$(docker port my-web 80 2>/dev/null)

if [[ "$STATUS" == "running" && "$IMAGE" == "my-nginx:v1" && "$PORT" == *":8080"* ]]; then
    exit 0
else
    echo "Container 'my-web' is not correct."
    echo "Found status: $STATUS (expected: running)"
    echo "Found image: $IMAGE (expected: my-nginx:v1)"
    echo "Found address of port 80: $PORT (should include :8080)"
    exit 1
fi
