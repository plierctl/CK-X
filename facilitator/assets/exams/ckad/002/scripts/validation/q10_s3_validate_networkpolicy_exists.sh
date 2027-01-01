#!/bin/bash
set -o pipefail
# Pod creation is graded separately; without the Pod, grade against the labels the question specifies.
labels=$(kubectl get pod secure-db -n networking -o json 2>/dev/null | jq -ce '.metadata.labels // {}') || labels='{"app":"db"}'
kubectl get networkpolicy -n networking -o json | jq -e --argjson labels "$labels" 'def selector($labels):
  . as $s |
  all(($s.matchLabels // {} | to_entries)[]; $labels[.key] == .value) and
  all($s.matchExpressions[]?; . as $e |
    if $e.operator == "In" then ($labels | has($e.key)) and (($e.values | index($labels[$e.key])) != null)
    elif $e.operator == "NotIn" then (($e.values | index($labels[$e.key])) == null)
    elif $e.operator == "Exists" then $labels | has($e.key)
    elif $e.operator == "DoesNotExist" then ($labels | has($e.key) | not)
    else false end);
def selected: [.items[] | select(.spec.podSelector | selector($labels))];
selected | length > 0' >/dev/null || { echo "No policy selects secure-db"; exit 1; }
