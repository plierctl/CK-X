#!/bin/bash
source "$(dirname "$0")/common.sh"

reset_namespace reports
reset_folder /tmp/exam/q13

printf 'rpt-7f3a91c2' > /tmp/exam/q13/token.txt
kubectl create configmap report-settings -n reports --from-literal=format=pdf --from-literal=locale=en
