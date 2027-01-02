#!/bin/bash

# Validate that the PersistentVolume exists. Its settings are checked in later steps.
if kubectl get pv pv-storage &> /dev/null; then
    exit 0
else
    echo "PersistentVolume 'pv-storage' does not exist."
    exit 1
fi
