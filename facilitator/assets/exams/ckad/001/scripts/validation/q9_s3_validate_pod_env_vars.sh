#!/bin/bash

# Validate that the Pod gets APP_ENV and LOG_LEVEL from the app-config ConfigMap.
# There are two correct ways:
#   envFrom - import the whole ConfigMap
#   env     - import one key at a time

# Way 1: the ConfigMap is imported as a whole. A prefix would change the variable names.
ENV_FROM=$(kubectl get pod config-pod -n workloads -o jsonpath='{.spec.containers[0].envFrom[*].configMapRef.name}' 2>/dev/null)
PREFIX=$(kubectl get pod config-pod -n workloads -o jsonpath='{.spec.containers[0].envFrom[?(@.configMapRef.name=="app-config")].prefix}' 2>/dev/null)

for NAME in APP_ENV LOG_LEVEL; do
    # Way 2: this variable is set on its own
    ENV_NAME=$(kubectl get pod config-pod -n workloads -o jsonpath="{.spec.containers[0].env[?(@.name==\"$NAME\")].name}" 2>/dev/null)
    CONFIGMAP=$(kubectl get pod config-pod -n workloads -o jsonpath="{.spec.containers[0].env[?(@.name==\"$NAME\")].valueFrom.configMapKeyRef.name}" 2>/dev/null)
    KEY=$(kubectl get pod config-pod -n workloads -o jsonpath="{.spec.containers[0].env[?(@.name==\"$NAME\")].valueFrom.configMapKeyRef.key}" 2>/dev/null)

    if [[ "$CONFIGMAP" == "app-config" && "$KEY" == "$NAME" ]]; then
        continue
    fi

    # If the variable is not set on its own, it must come from the imported ConfigMap
    if [[ "$ENV_NAME" == "" && "$ENV_FROM" == "app-config" && "$PREFIX" == "" ]]; then
        continue
    fi

    echo "$NAME does not come from the ConfigMap 'app-config'."
    exit 1
done

exit 0
