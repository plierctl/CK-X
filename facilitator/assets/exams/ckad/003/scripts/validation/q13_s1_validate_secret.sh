#!/bin/bash
# Question 13, step 1: the Secret holds the token
source "$(dirname "$0")/common.sh"

target secret api-token -n reports

check "token" "rpt-7f3a91c2" "$(field .data.token | base64 --decode)"

finish
