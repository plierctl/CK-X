#!/bin/bash
# Question 8, step 2: the missing setting comes from the ConfigMap
source "$(dirname "$0")/common.sh"

target deployment notifier -n alerts

source='.spec.template.spec.containers[0].env[?(@.name=="SMTP_HOST")].valueFrom.configMapKeyRef'
check "ConfigMap" "notifier-config" "$(field "$source.name")"
check "key" "mail-server" "$(field "$source.key")"

finish
