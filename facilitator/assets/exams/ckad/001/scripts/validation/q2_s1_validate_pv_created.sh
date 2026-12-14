#!/bin/bash
# Award creation credit independently of PV configuration.
if ! kubectl get pv pv-storage >/dev/null; then
    echo "PersistentVolume pv-storage does not exist"
    exit 1
fi
