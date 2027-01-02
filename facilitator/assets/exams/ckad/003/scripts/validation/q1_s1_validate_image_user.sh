#!/bin/bash

# Validate that the image runs as user 1001
IMAGE_USER=$(docker image inspect orchard-web:2.0 --format '{{.Config.User}}' 2>/dev/null)

# USER can also name a group, as in 1001:1001
if [[ "$IMAGE_USER" == "1001" || "$IMAGE_USER" == "1001:"* ]]; then
    exit 0
else
    echo "Image 'orchard-web:2.0' does not run as the correct user."
    echo "Found user: $IMAGE_USER (expected: 1001)"
    exit 1
fi
