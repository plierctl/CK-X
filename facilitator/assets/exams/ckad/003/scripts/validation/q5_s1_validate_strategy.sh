#!/bin/bash
# Question 5, step 1: ledger updates one Pod at a time without losing capacity
source "$(dirname "$0")/common.sh"

target deployment ledger -n finance

check "strategy" "RollingUpdate" "$(field .spec.strategy.type)"
check "maxSurge" "1" "$(field .spec.strategy.rollingUpdate.maxSurge)"
check "maxUnavailable" "0" "$(field .spec.strategy.rollingUpdate.maxUnavailable)"

finish
