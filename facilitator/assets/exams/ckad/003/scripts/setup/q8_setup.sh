#!/bin/bash
source "$(dirname "$0")/common.sh"

reset_namespace alerts
reset_folder /tmp/exam/q8

kubectl apply -f - <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: notifier-config
  namespace: alerts
data:
  mail-server: smtp.internal.example.com
  retries: "3"
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: notifier
  namespace: alerts
spec:
  replicas: 1
  selector:
    matchLabels:
      app: notifier
  template:
    metadata:
      labels:
        app: notifier
    spec:
      terminationGracePeriodSeconds: 1
      containers:
      - name: notifier
        image: busybox:1.36
        command:
        - sh
        - -c
        - |
          if [ -z "$SMTP_HOST" ]; then
            echo "FATAL: SMTP_HOST is not set"
            exit 1
          fi
          echo "sending mail through $SMTP_HOST"
          sleep 3600
EOF
