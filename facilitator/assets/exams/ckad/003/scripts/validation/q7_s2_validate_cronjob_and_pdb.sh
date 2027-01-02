#!/bin/bash

# Validate that the CronJob and the PodDisruptionBudget exist with the same settings
SCHEDULE=$(kubectl get cronjob nightly-archive -n archive -o jsonpath='{.spec.schedule}' 2>/dev/null)
MIN_AVAILABLE=$(kubectl get poddisruptionbudget archive-web -n archive -o jsonpath='{.spec.minAvailable}' 2>/dev/null)
APP_LABEL=$(kubectl get poddisruptionbudget archive-web -n archive -o jsonpath='{.spec.selector.matchLabels.app}' 2>/dev/null)

if [[ "$SCHEDULE" == "30 1 * * *" &&
      "$MIN_AVAILABLE" == "1" &&
      "$APP_LABEL" == "archive-web" ]]; then
    exit 0
else
    echo "The CronJob or the PodDisruptionBudget is not correct."
    echo "Found CronJob schedule: $SCHEDULE (expected: 30 1 * * *)"
    echo "Found PodDisruptionBudget minAvailable: $MIN_AVAILABLE (expected: 1)"
    echo "Found PodDisruptionBudget selector: $APP_LABEL (expected: archive-web)"
    exit 1
fi
