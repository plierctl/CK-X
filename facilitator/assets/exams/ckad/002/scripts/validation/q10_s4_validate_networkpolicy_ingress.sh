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
def applies: (.spec.policyTypes // (["Ingress"] + (if (.spec.egress // [] | length) > 0 then ["Egress"] else [] end))) | index("Ingress") != null;
# True when a selector is exactly key=value, written as matchLabels, a single-value In expression, or both.
def exactly($key; $value):
  (.matchLabels // {}) as $l | (.matchExpressions // []) as $e |
  (($l | length) + ($e | length) > 0) and
  ($l == {} or $l == {($key): $value}) and
  all($e[]; .key == $key and .operator == "In" and .values == [$value]);
def validpeer: .ipBlock == null and
  (.namespaceSelector == null or (.namespaceSelector | exactly("kubernetes.io/metadata.name"; "networking"))) and
  (.podSelector != null) and (.podSelector | exactly("role"; "frontend"));
def validport: (.protocol // "TCP") == "TCP" and .port == 5432 and (.endPort == null or .endPort == 5432);
[ selected[] | select(applies) | .spec.ingress[]? ] as $rules |
($rules | length > 0) and
all($rules[]; ((.from // []) | length > 0) and ((.ports // []) | length > 0) and
  all(.from[]; validpeer) and all(.ports[]; validport))
' >/dev/null || { echo "Expected only same-namespace TCP 5432 ingress for role=frontend"; exit 1; }
