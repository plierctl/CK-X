#!/bin/bash
# Question 2, step 3: the node's /var/log is mounted read-only at /host/log
source "$(dirname "$0")/common.sh"

target daemonset node-agent -n fleet
pod=.spec.template.spec

mount="$pod.containers[0].volumeMounts[?(@.mountPath==\"/host/log\")]"
volume=$(field "$mount.name")
check "node path" "/var/log" "$(field "$pod.volumes[?(@.name==\"$volume\")].hostPath.path")"
check "readOnly" "true" "$(field "$mount.readOnly")"

finish
