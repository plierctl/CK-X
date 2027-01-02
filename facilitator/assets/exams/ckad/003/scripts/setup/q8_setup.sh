#!/bin/bash

# Setup for question 8. Running it again resets the question.
kubectl delete namespace alerts --ignore-not-found
kubectl create namespace alerts
rm -rf /tmp/exam/q8
mkdir -p /tmp/exam/q8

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
