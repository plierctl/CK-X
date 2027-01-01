#!/bin/bash
# Question 15, step 3: the NetworkPolicies recognise the db Pod
source "$(dirname "$0")/common.sh"

target pod db -n clinic

check "label role" "db" "$(field .metadata.labels.role)"

finish
