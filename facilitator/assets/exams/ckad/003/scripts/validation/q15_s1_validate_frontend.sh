#!/bin/bash
# Question 15, step 1: the NetworkPolicies recognise the frontend Pod
source "$(dirname "$0")/common.sh"

target pod frontend -n clinic

check "label role" "frontend" "$(field .metadata.labels.role)"

finish
