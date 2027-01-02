#!/bin/bash

# Validate that both containers mount the same volume at /shared. The volume can have any name.
MAIN_VOLUME=$(kubectl get pod app-with-init -n init-containers -o jsonpath='{.spec.containers[0].volumeMounts[?(@.mountPath=="/shared")].name}' 2>/dev/null)
INIT_VOLUME=$(kubectl get pod app-with-init -n init-containers -o jsonpath='{.spec.initContainers[0].volumeMounts[?(@.mountPath=="/shared")].name}' 2>/dev/null)

if [[ "$MAIN_VOLUME" != "" && "$MAIN_VOLUME" == "$INIT_VOLUME" ]]; then
    exit 0
else
    echo "The two containers do not share a volume at /shared."
    echo "Found volume in the main container: $MAIN_VOLUME"
    echo "Found volume in the init container: $INIT_VOLUME"
    exit 1
fi
