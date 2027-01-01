#!/bin/bash
# Question 9, step 1: the failing worker was found
source "$(dirname "$0")/common.sh"

check "Pod name" "worker-c" "$(tr -d '[:space:]' < /tmp/exam/q9/pod.txt)"

finish
