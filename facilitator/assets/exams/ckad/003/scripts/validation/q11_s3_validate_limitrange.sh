#!/bin/bash
# Question 11, step 3: containers without resources get defaults
source "$(dirname "$0")/common.sh"

target limitrange container-defaults -n sandbox-team
limits='.spec.limits[?(@.type=="Container")]'

check "default CPU request" "50m" "$(field "$limits.defaultRequest.cpu")"
check "default memory request" "64Mi" "$(field "$limits.defaultRequest.memory")"
check "default CPU limit" "100m" "$(field "$limits.default.cpu")"
check "default memory limit" "128Mi" "$(field "$limits.default.memory")"

finish
