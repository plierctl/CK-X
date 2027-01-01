#!/bin/bash
# Question 11, step 5: the Pod is Running and Ready
source "$(dirname "$0")/common.sh"

target pod secure-app -n security

check "phase" "Running" "$(field .status.phase)"
check "Ready condition" "True" "$(field '.status.conditions[?(@.type=="Ready")].status')"

finish
