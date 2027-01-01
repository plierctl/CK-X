#!/bin/bash
# Question 2, step 5: the PersistentVolume has the right hostPath and StorageClass
source "$(dirname "$0")/common.sh"

target pv pv-storage

check "hostPath" "/mnt/data" "$(field .spec.hostPath.path)"
check "storageClassName" "fast-storage" "$(field .spec.storageClassName)"

finish
