#!/bin/bash
# Question 7, step 2: the CronJob and PodDisruptionBudget exist with the same settings
source "$(dirname "$0")/common.sh"

target cronjob nightly-archive -n archive
check "schedule" "30 1 * * *" "$(field .spec.schedule)"

target poddisruptionbudget archive-web -n archive
check "minAvailable" "1" "$(field .spec.minAvailable)"
check "selector" "archive-web" "$(field .spec.selector.matchLabels.app)"

finish
