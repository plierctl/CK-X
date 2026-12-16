#!/bin/bash
set -o pipefail
labels=$(kubectl get pod secure-db -n networking -o json | jq -ce '.metadata.labels') || exit 1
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
def applies: (.spec.policyTypes // (["Ingress"] + (if (.spec.egress // [] | length) > 0 then ["Egress"] else [] end))) | index("Egress") != null;
def validpeer: (.namespaceSelector == null and .ipBlock == null and
  (.podSelector != null) and
  ((.podSelector.matchLabels // {}) == {"role":"monitoring"}) and
  ((.podSelector.matchExpressions // []) | length == 0));
def validport: (.protocol // "TCP") == "TCP" and .port == 8080 and (.endPort == null or .endPort == 8080);
[ selected[] | select(applies) | .spec.egress[]? ] as $rules |
($rules | length > 0) and
all($rules[]; ((.to // []) | length > 0) and ((.ports // []) | length > 0) and
  all(.to[]; validpeer) and all(.ports[]; validport))
' >/dev/null || { echo "Expected only same-namespace TCP 8080 egress for role=monitoring"; exit 1; }
