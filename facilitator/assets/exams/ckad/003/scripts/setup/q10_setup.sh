#!/bin/bash
source "$(dirname "$0")/common.sh"

reset_namespace audit
kubectl create deployment inventory-reader -n audit --image=busybox:1.36 -- sleep 3600
