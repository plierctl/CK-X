#!/bin/bash
# Question 3, step 3: the new Pod is running and log-tail prints the orders
source "$(dirname "$0")/common.sh"

target deployment orders -n bakery

check_rollout 1

if ! kubectl logs deployment/orders -n bakery -c log-tail --tail=20 | grep -q "order received"; then
  echo "❌ log-tail does not print any orders"
  failed=1
fi

finish
