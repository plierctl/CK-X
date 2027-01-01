#!/bin/bash
# Question 1, step 2: the image sets APP_VERSION
source "$(dirname "$0")/common.sh"

version=$(docker image inspect orchard-web:2.0 --format '{{range .Config.Env}}{{println .}}{{end}}' | grep '^APP_VERSION=')
check "environment variable" "APP_VERSION=2.0" "$version"

finish
