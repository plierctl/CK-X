#!/bin/bash
# Question 1, step 3: the image was saved to an archive with its tag
source "$(dirname "$0")/common.sh"

tags=$(tar -xOf /tmp/exam/q1/orchard-web.tar manifest.json | jq -r '.[].RepoTags[]')
check "image in archive" "orchard-web:2.0" "$tags"

finish
