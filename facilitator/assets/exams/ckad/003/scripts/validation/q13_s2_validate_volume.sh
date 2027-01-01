#!/bin/bash
# Question 13, step 2: one volume at /etc/report combines the Secret and the ConfigMap
source "$(dirname "$0")/common.sh"

target pod reporter -n reports

volume=$(field '.spec.containers[0].volumeMounts[?(@.mountPath=="/etc/report")].name')
projected=".spec.volumes[?(@.name==\"$volume\")].projected"

check "Secret" "api-token" "$(field "$projected.sources[*].secret.name")"
check "ConfigMap" "report-settings" "$(field "$projected.sources[*].configMap.name")"
# Kubernetes stores file modes as decimal numbers: 0400 is 256.
check "defaultMode" "256" "$(field "$projected.defaultMode")"

finish
