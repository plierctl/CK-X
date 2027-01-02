#!/bin/bash

# Setup for question 16. Running it again resets the question.
kubectl delete namespace library --ignore-not-found
kubectl create namespace library

kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: search
  namespace: library
spec:
  replicas: 2
  selector:
    matchLabels:
      app: search
  template:
    metadata:
      labels:
        app: search
    spec:
      containers:
      - name: search
        image: nginx:1.26-alpine
        ports:
        - name: web
          containerPort: 80
        readinessProbe:
          httpGet:
            path: /
            port: 8081
          periodSeconds: 3
---
apiVersion: v1
kind: Service
metadata:
  name: search
  namespace: library
spec:
  selector:
    app: search
  ports:
  - port: 80
    targetPort: http
EOF
