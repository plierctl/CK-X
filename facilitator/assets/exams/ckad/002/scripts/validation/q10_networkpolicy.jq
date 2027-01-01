# Helper functions for the three Question 10 NetworkPolicy graders.
#
# These use jq because NetworkPolicies add up: if any one rule in any policy allows too much,
# the Pod is exposed. So every rule of every policy has to be checked, which jsonpath cannot do.

# Does a label selector match a Pod with these labels?
def matches($labels):
  # matchLabels: every label must have the same value on the Pod
  all((.matchLabels // {} | to_entries)[];
      $labels[.key] == .value)
  and
  # matchExpressions: every expression must be true
  all((.matchExpressions // [])[];
      $labels[.key] as $value
      | if   .operator == "In"           then .values | any(. == $value)
        elif .operator == "NotIn"        then .values | all(. != $value)
        elif .operator == "Exists"       then $value != null
        elif .operator == "DoesNotExist" then $value == null
        else false
        end);

# Does a label selector require exactly key=value and nothing else?
# It can be written as matchLabels {key: value} or matchExpressions {key In [value]}.
def requires_only($key; $value):
  (.matchLabels // {}) as $match_labels
  | (.matchExpressions // []) as $expressions
  | ($match_labels != {} or $expressions != [])          # an empty selector matches everything
    and ($match_labels == {} or $match_labels == {($key): $value})
    and all($expressions[]; .key == $key and .operator == "In" and .values == [$value]);

# List the NetworkPolicies that apply to the secure-db Pod, which the question labels app=db.
def policies_for_db:
  [.items[] | select(.spec.podSelector | matches({"app": "db"}))];

# Is this "from"/"to" entry limited to Pods with the given role in the networking namespace?
def is_role($role):
  .ipBlock == null
  and .podSelector != null
  and (.podSelector | requires_only("role"; $role))
  # No namespaceSelector means "the policy's own namespace". Naming that namespace is also fine.
  and (.namespaceSelector == null
       or (.namespaceSelector | requires_only("kubernetes.io/metadata.name"; "networking")));

# Is this "ports" entry limited to one TCP port?
def is_tcp_port($port):
  (.protocol // "TCP") == "TCP"
  and .port == $port
  and (.endPort // $port) == $port;

# Given all rules for one direction, is the only allowed traffic $role on TCP $port?
# $peers is "from" for ingress rules and "to" for egress rules.
def only_allow($peers; $role; $port):
  length > 0
  and all(.[];
      # A rule with no peers allows everyone, and a rule with no ports allows every port.
      (.[$peers] // []) != []
      and (.ports // []) != []
      and all(.[$peers][]; is_role($role))
      and all(.ports[]; is_tcp_port($port)));

# Collect the rules for one direction. A direction missing from policyTypes is ignored by Kubernetes.
# (The API server always fills in policyTypes.)
def ingress_rules: [policies_for_db[].spec | select(.policyTypes | index("Ingress")) | .ingress[]?];
def egress_rules:  [policies_for_db[].spec | select(.policyTypes | index("Egress"))  | .egress[]?];
