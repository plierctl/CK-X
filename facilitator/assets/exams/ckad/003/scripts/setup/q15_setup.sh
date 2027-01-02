#!/bin/bash

# Setup for question 15. Running it again resets the question.
kubectl delete namespace clinic --ignore-not-found
kubectl create namespace clinic

kubectl run frontend -n clinic --image=nginx:1.26-alpine --labels=role=front
kubectl run api -n clinic --image=nginx:1.26-alpine --labels=role=backend
kubectl run db -n clinic --image=nginx:1.26-alpine --labels=role=database

kubectl apply -f - <<'EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: deny-all
  namespace: clinic
spec:
  podSelector: {}
  policyTypes: ["Ingress"]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-to-api
  namespace: clinic
spec:
  podSelector:
    matchLabels:
      role: api
  policyTypes: ["Ingress"]
  ingress:
  - from:
    - podSelector:
        matchLabels:
          role: frontend
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-to-db
  namespace: clinic
spec:
  podSelector:
    matchLabels:
      role: db
  policyTypes: ["Ingress"]
  ingress:
  - from:
    - podSelector:
        matchLabels:
          role: api
EOF
