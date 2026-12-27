#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
chart=charts/enderdash-agent
example=examples/agent.yaml
image=ghcr.io/enderdash-com/enderdash-agent
version=$(yq -r '.image.tag' "$example")
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
helm lint --strict "$chart"

render() {
  helm template enderdash-agent "$chart" --namespace pilot "$@"
}
check_deployment() {
  local manifest=$1 tag=$2 secret=$3 deployment
  if [[ -n "$(yq -N -r 'select(.kind == "Namespace" or .kind == "Secret") | .kind' <<<"$manifest")" ]]; then
    echo "A fresh installation must leave the namespace and agent Secret to the operator" >&2
    return 1
  fi
  deployment=$(yq -N 'select(.kind == "Deployment") | .spec.template.spec' <<<"$manifest")
  [[ "$(yq -r '.containers[] | select(.name == "agent") | .image' <<<"$deployment")" == "$image:$tag" ]]
  [[ "$(yq -r '.containers[].env[] | select(.name == "ENDERDASH_AGENT_KEY") | .valueFrom.secretKeyRef.name' <<<"$deployment")" == "$secret" ]]
  [[ "$(yq -r '.containers[].env[] | select(.name == "ENDERDASH_AGENT_KEY") | .valueFrom.secretKeyRef.key' <<<"$deployment")" == agentKey ]]
  [[ "$(yq -r '.containers[].volumeMounts[] | select(.name == "data") | .mountPath' <<<"$deployment")" == /enderdash/data ]]
  [[ "$(yq -N -r 'select(.kind == "ClusterRoleBinding") | .subjects[0].namespace' <<<"$manifest")" == pilot ]]
}

default=$(render)
check_deployment "$default" latest enderdash-agent
[[ "$(yq -N -r 'select(.kind == "ClusterRole") | .rules[0].verbs[]' <<<"$default")" == "*" ]]
[[ "$(yq -N -r 'select(.kind == "Deployment") | .spec.template.spec.volumes[0] | has("emptyDir")' <<<"$default")" == true ]]
pinned=$(render -f "$example" --set agentKeySecret.name=custom-key --set persistence.enabled=true --set persistence.existingClaim=agent-data)
check_deployment "$pinned" "$version" custom-key
[[ "$(yq -N -r 'select(.kind == "Deployment") | .spec.template.spec.volumes[0].persistentVolumeClaim.claimName' <<<"$pinned")" == agent-data ]]
verbs=$(yq -N -r 'select(.kind == "ClusterRole") | .rules[].verbs[]' <<<"$pinned" | sort -u)
[[ "$verbs" == $'get\nlist\nwatch' ]]
check_deployment "$(render -f "$example" --set-string image.tag=2.1.22)" 2.1.22 enderdash-agent
if render --set rbac.mode=readolny >/dev/null 2>&1; then
  echo "Expected the schema to reject an unknown access mode" >&2
  exit 1
fi
echo "Validated the default deployment, $version and an agent rollback"
