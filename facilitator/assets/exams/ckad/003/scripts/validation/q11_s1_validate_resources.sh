#!/bin/bash
# Question 11, step 1: render has the requested resources
source "$(dirname "$0")/common.sh"

target deployment render -n sandbox-team
resources=.spec.template.spec.containers[0].resources

check "CPU request" "100m" "$(field $resources.requests.cpu)"
check "memory request" "128Mi" "$(field $resources.requests.memory)"
check "CPU limit" "200m" "$(field $resources.limits.cpu)"
check "memory limit" "256Mi" "$(field $resources.limits.memory)"

finish
