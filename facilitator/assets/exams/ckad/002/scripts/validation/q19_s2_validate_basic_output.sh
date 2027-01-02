#!/bin/bash

# Validate that /tmp/pod-images.txt lists name, namespace and image of the Pods in all namespaces
FILE=/tmp/pod-images.txt

# The ".*" between the words allows any number of spaces
if ! grep -q "nginx-pod.*custom-columns-demo.*nginx:1.19" $FILE; then
    echo "$FILE does not list nginx-pod with its namespace and image."
    exit 1
fi

if ! grep -q "busybox-pod.*custom-columns-demo.*busybox:latest" $FILE; then
    echo "$FILE does not list busybox-pod with its namespace and image."
    exit 1
fi

# Pods in kube-system show that all namespaces are included
if ! grep -q "kube-system" $FILE; then
    echo "$FILE does not list Pods from all namespaces."
    exit 1
fi

exit 0
