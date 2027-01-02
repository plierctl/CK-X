#!/bin/bash

# Validate that the Service exists. The question does not say which Pods it must select.
if kubectl get service myservice -n init-containers &> /dev/null; then
    exit 0
else
    echo "Service 'myservice' does not exist in the 'init-containers' namespace."
    exit 1
fi
