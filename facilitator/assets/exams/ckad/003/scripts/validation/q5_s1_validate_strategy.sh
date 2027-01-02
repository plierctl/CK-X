#!/bin/bash

# Validate that ledger updates one Pod at a time without losing capacity
STRATEGY=$(kubectl get deployment ledger -n finance -o jsonpath='{.spec.strategy.type}' 2>/dev/null)
MAX_SURGE=$(kubectl get deployment ledger -n finance -o jsonpath='{.spec.strategy.rollingUpdate.maxSurge}' 2>/dev/null)
MAX_UNAVAILABLE=$(kubectl get deployment ledger -n finance -o jsonpath='{.spec.strategy.rollingUpdate.maxUnavailable}' 2>/dev/null)

if [[ "$STRATEGY" == "RollingUpdate" &&
      "$MAX_SURGE" == "1" &&
      ("$MAX_UNAVAILABLE" == "0" || "$MAX_UNAVAILABLE" == "0%") ]]; then
    exit 0
else
    echo "The update strategy of 'ledger' is not correct."
    echo "Found strategy: $STRATEGY (expected: RollingUpdate)"
    echo "Found maxSurge: $MAX_SURGE (expected: 1)"
    echo "Found maxUnavailable: $MAX_UNAVAILABLE (expected: 0)"
    exit 1
fi
