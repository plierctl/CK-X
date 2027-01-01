#!/bin/bash
# Question 4, step 4: the Pod gets DB_HOST, DB_PORT and DB_NAME from the app-config ConfigMap.
# Two styles are valid, and they can be mixed:
#   envFrom: import the whole ConfigMap
#   env:     import one key at a time with configMapKeyRef (this wins if both set the same name)
source "$(dirname "$0")/common.sh"

target pod app-pod -n configuration
container=.spec.containers[0]

# If several ConfigMaps set the same name, the last one wins, so app-config must be last.
envfrom_configmaps=$(field "$container.envFrom[*].configMapRef.name")
last_configmap=${envfrom_configmaps##* }
# A prefix would rename the variables, for example to APP_DB_HOST.
prefix=$(field "$container.envFrom[?(@.configMapRef.name==\"app-config\")].prefix")

for name in DB_HOST DB_PORT DB_NAME; do
  env="$container.env[?(@.name==\"$name\")]"

  if [ -n "$(field "$env.name")" ]; then
    check "$name ConfigMap" "app-config" "$(field "$env.valueFrom.configMapKeyRef.name")"
    check "$name key" "$name" "$(field "$env.valueFrom.configMapKeyRef.key")"
  else
    check "$name ConfigMap (envFrom)" "app-config" "$last_configmap"
    check "$name prefix (envFrom)" "" "$prefix"
  fi
done

finish
