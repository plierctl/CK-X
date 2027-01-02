#!/bin/bash

# Setup for question 5. Running it again resets the question.
kubectl delete namespace finance --ignore-not-found
kubectl create namespace finance

kubectl create deployment ledger -n finance --image=nginx:1.26-alpine --replicas=3
kubectl create deployment invoice -n finance --image=nginx:1.25-alpine --replicas=2

# Give invoice a history: wait for each revision to be recorded before making the next one.
wait_for_revision() {
  for _ in $(seq 30); do
    revision=$(kubectl get deployment invoice -n finance -o jsonpath='{.metadata.annotations.deployment\.kubernetes\.io/revision}')
    [ "$revision" = "$1" ] && return
    sleep 1
  done
}
wait_for_revision 1
kubectl set image deployment/invoice -n finance nginx=nginx:1.26-alpine
wait_for_revision 2
kubectl set image deployment/invoice -n finance nginx=nginx:1.26-alpin
wait_for_revision 3
