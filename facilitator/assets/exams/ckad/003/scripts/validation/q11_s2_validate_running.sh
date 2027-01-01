#!/bin/bash
# Question 11, step 2: all replicas run within the original quota
source "$(dirname "$0")/common.sh"

target resourcequota team-quota -n sandbox-team
check "quota for CPU requests" "400m" "$(field '.spec.hard.requests\.cpu')"
check "quota for memory requests" "512Mi" "$(field '.spec.hard.requests\.memory')"

target deployment render -n sandbox-team
check_rollout 3

finish
