#!/bin/bash

# Setup for question 4. Running it again resets the question.
kubectl delete namespace market --ignore-not-found
kubectl create namespace market

kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: storefront-stable
  namespace: market
spec:
  replicas: 5
  selector:
    matchLabels:
      app: storefront
      track: stable
  template:
    metadata:
      labels:
        app: storefront
        track: stable
    spec:
      containers:
      - name: web
        image: nginx:1.26-alpine
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: storefront
  namespace: market
spec:
  selector:
    app: storefront
    track: stable
  ports:
  - port: 80
    targetPort: 80
EOF
