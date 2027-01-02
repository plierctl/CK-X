#!/bin/bash

# Validate that /tmp/all-container-images.txt lists all images of a Pod, separated by a comma
FILE=/tmp/all-container-images.txt

# The ".*" between the words allows spaces or commas
if grep -q "multi-container-pod.*custom-columns-demo.*nginx:alpine,busybox:1.34" $FILE; then
    exit 0
else
    echo "$FILE does not list multi-container-pod with its namespace and both images."
    echo "Expected on one line: multi-container-pod, custom-columns-demo, nginx:alpine,busybox:1.34"
    exit 1
fi
