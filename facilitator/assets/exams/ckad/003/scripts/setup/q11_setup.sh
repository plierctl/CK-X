#!/bin/bash

# Setup for question 11. Running it again resets the question.
kubectl delete namespace sandbox-team --ignore-not-found
kubectl create namespace sandbox-team

kubectl apply -f - <<'EOF'
apiVersion: v1
kind: ResourceQuota
metadata:
  name: team-quota
  namespace: sandbox-team
spec:
  hard:
    requests.cpu: 400m
    requests.memory: 512Mi
    limits.cpu: 800m
    limits.memory: 1Gi
EOF
kubectl create deployment render -n sandbox-team --image=nginx:1.26-alpine --replicas=3
