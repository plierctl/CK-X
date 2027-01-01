#!/bin/bash
# Question 8, step 3: notifier runs, and its start command was not changed
source "$(dirname "$0")/common.sh"

target deployment notifier -n alerts

if [[ "$(field '.spec.template.spec.containers[0].command[2]')" != *"SMTP_HOST is not set"* ]]; then
  echo "❌ the start command was changed"
  failed=1
fi
check_rollout 1

finish
