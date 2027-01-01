#!/bin/bash
# Question 10, step 1: the Deployment runs with the new ServiceAccount
source "$(dirname "$0")/common.sh"

target serviceaccount inventory-sa -n audit
target deployment inventory-reader -n audit

check "serviceAccountName" "inventory-sa" "$(field .spec.template.spec.serviceAccountName)"
check_rollout 1

finish
