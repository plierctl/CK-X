#!/bin/bash
# Question 12, step 3: the Pods run, and the namespace rules were not relaxed
source "$(dirname "$0")/common.sh"

target namespace edge
check "enforced Pod Security level" "restricted" "$(field '.metadata.labels.pod-security\.kubernetes\.io/enforce')"

target deployment gateway -n edge
check_rollout 2

finish
