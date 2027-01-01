#!/bin/bash
# Question 9, step 2: only the failing worker is in quarantine
source "$(dirname "$0")/common.sh"

target pods -n imports -l quarantine=true

check "Pods in quarantine" "worker-c" "$(field '.items[*].metadata.name')"

finish
