#!/bin/bash

# Setup for question 6. Running it again resets the question.
kubectl delete namespace catalog-prod --ignore-not-found
kubectl create namespace catalog-prod
rm -rf /tmp/exam/q6
mkdir -p /tmp/exam/q6
mkdir -p /tmp/exam/q6/base

cat > /tmp/exam/q6/base/deployment.yaml <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: catalog
spec:
  replicas: 1
  selector:
    matchLabels:
      app: catalog
  template:
    metadata:
      labels:
        app: catalog
    spec:
      containers:
      - name: web
        image: nginx:1.26-alpine
        ports:
        - containerPort: 80
EOF

cat > /tmp/exam/q6/base/service.yaml <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: catalog
spec:
  selector:
    app: catalog
  ports:
  - port: 80
EOF

cat > /tmp/exam/q6/base/kustomization.yaml <<'EOF'
resources:
- deployment.yaml
- service.yaml
EOF
