#!/bin/bash

# Validate that the image was saved to an archive with its tag
TAGS=$(tar -xOf /tmp/exam/q1/orchard-web.tar manifest.json 2>/dev/null | jq -r '.[].RepoTags[]')

if [[ "$TAGS" == "orchard-web:2.0" ]]; then
    exit 0
else
    echo "The archive /tmp/exam/q1/orchard-web.tar does not contain the image."
    echo "Found image: $TAGS (expected: orchard-web:2.0)"
    exit 1
fi
