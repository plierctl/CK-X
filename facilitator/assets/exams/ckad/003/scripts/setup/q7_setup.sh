#!/bin/bash

# Setup for question 7. Running it again resets the question.
kubectl delete namespace archive --ignore-not-found
kubectl create namespace archive
rm -rf /tmp/exam/q7
mkdir -p /tmp/exam/q7

cat > /tmp/exam/q7/legacy.yaml <<'EOF'
apiVersion: batch/v1beta1
kind: CronJob
metadata:
  name: nightly-archive
  namespace: archive
spec:
  schedule: "30 1 * * *"
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: Never
          containers:
          - name: archive
            image: busybox:1.36
            command: ["sh", "-c", "echo archiving"]
---
apiVersion: policy/v1beta1
kind: PodDisruptionBudget
metadata:
  name: archive-web
  namespace: archive
spec:
  minAvailable: 1
  selector:
    matchLabels:
      app: archive-web
---
apiVersion: networking.k8s.io/v1beta1
kind: Ingress
metadata:
  name: archive-web
  namespace: archive
spec:
  rules:
  - host: archive.example.com
    http:
      paths:
      - path: /
        backend:
          serviceName: archive-web
          servicePort: 80
EOF
