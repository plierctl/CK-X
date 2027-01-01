#!/bin/bash
# Question 3, step 2: log-tail shares the app's log folder
source "$(dirname "$0")/common.sh"

target deployment orders -n bakery

mount='.spec.template.spec.initContainers[?(@.name=="log-tail")].volumeMounts[?(@.mountPath=="/var/log/app")]'
check "volume at /var/log/app" "logs" "$(field "$mount.name")"

finish
