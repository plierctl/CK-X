#!/bin/bash

# Setup for question 13. Running it again resets the question.
kubectl delete namespace reports --ignore-not-found
kubectl create namespace reports
rm -rf /tmp/exam/q13
mkdir -p /tmp/exam/q13

printf 'rpt-7f3a91c2' > /tmp/exam/q13/token.txt
kubectl create configmap report-settings -n reports --from-literal=format=pdf --from-literal=locale=en
