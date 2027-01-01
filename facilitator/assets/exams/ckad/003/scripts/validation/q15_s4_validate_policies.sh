#!/bin/bash
# Question 15, step 4: traffic can flow and the NetworkPolicies were not changed
source "$(dirname "$0")/common.sh"

for name in frontend api db; do
  target pod $name -n clinic
  check "$name label" "$name" "$(field .metadata.labels.role)"
done

target networkpolicy -n clinic
check "NetworkPolicies" "allow-to-api allow-to-db deny-all" "$(field '.items[*].metadata.name')"

target networkpolicy allow-to-api -n clinic
check "allow-to-api applies to" "api" "$(field .spec.podSelector.matchLabels.role)"
check "allow-to-api allows" "frontend" "$(field '.spec.ingress[*].from[*].podSelector.matchLabels.role')"

target networkpolicy allow-to-db -n clinic
check "allow-to-db applies to" "db" "$(field .spec.podSelector.matchLabels.role)"
check "allow-to-db allows" "api" "$(field '.spec.ingress[*].from[*].podSelector.matchLabels.role')"

finish
