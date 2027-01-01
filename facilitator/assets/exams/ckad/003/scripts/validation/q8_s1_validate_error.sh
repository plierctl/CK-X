#!/bin/bash
# Question 8, step 1: the error message was found
source "$(dirname "$0")/common.sh"

if ! grep -q "SMTP_HOST is not set" /tmp/exam/q8/error.txt; then
  echo "❌ error.txt does not contain the error message"
  failed=1
fi

finish
