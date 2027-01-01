#!/bin/bash
# Question 1, step 1: the image runs as user 1001
source "$(dirname "$0")/common.sh"

user=$(docker image inspect orchard-web:2.0 --format '{{.Config.User}}')
# USER can also name a group, as in 1001:1001. Only the user matters here.
check "image user" "1001" "${user%%:*}"

finish
