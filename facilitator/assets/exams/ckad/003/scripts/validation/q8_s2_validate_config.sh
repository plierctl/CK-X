#!/bin/bash

# Validate that the missing setting comes from the ConfigMap
CONFIGMAP=$(kubectl get deployment notifier -n alerts -o jsonpath='{.spec.template.spec.containers[0].env[?(@.name=="SMTP_HOST")].valueFrom.configMapKeyRef.name}' 2>/dev/null)
KEY=$(kubectl get deployment notifier -n alerts -o jsonpath='{.spec.template.spec.containers[0].env[?(@.name=="SMTP_HOST")].valueFrom.configMapKeyRef.key}' 2>/dev/null)

if [[ "$CONFIGMAP" == "notifier-config" &&
      "$KEY" == "mail-server" ]]; then
    exit 0
else
    echo "SMTP_HOST does not come from the ConfigMap."
    echo "Found ConfigMap: $CONFIGMAP (expected: notifier-config)"
    echo "Found key: $KEY (expected: mail-server)"
    exit 1
fi
