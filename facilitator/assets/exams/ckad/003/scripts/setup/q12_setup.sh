#!/bin/bash
source "$(dirname "$0")/common.sh"

reset_namespace edge
kubectl label namespace edge pod-security.kubernetes.io/enforce=restricted
kubectl create deployment gateway -n edge --image=busybox:1.36 --replicas=2 -- sleep 3600
