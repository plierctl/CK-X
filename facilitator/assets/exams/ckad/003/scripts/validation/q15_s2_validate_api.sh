#!/bin/bash
# Question 15, step 2: the NetworkPolicies recognise the api Pod
source "$(dirname "$0")/common.sh"

target pod api -n clinic

check "label role" "api" "$(field .metadata.labels.role)"

finish
