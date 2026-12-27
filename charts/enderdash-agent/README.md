# Enderdash Agent

Installs the Enderdash standalone agent in a Kubernetes cluster.

## Before you begin

- Kubernetes 1.24 or newer
- Helm 3
- An agent key from the Enderdash server setup page

## Install

Create the namespace and Secret if they do not already exist. Keep the key
out of the chart values. The user installing the chart needs permission to
create the cluster role and binding. Read-only mode still grants the agent
read access to Secrets across the cluster.

```bash
kubectl create namespace enderdash
kubectl -n enderdash create secret generic enderdash-agent \
  --from-literal=agentKey='<agentKey>'
```

Add the Helm repository and install the chart in read-only mode.

```bash
helm repo add enderdash https://charts.enderdash.com
helm repo update
helm install enderdash-agent enderdash/enderdash-agent \
  --namespace enderdash --version 0.1.8 --set rbac.mode=readonly
```

To check the deployment:

```bash
helm list -n enderdash
kubectl -n enderdash get pods -l app.kubernetes.io/name=enderdash-agent
```

The default install grants Enderdash cluster-wide Kubernetes permissions so it
can manage workloads, exec sessions, port-forwards, debug containers, and YAML
apply or delete operations.

## Upgrade a previous release

Back up persistent data and record the working revision before upgrading.
Keep the release name, namespace and ownership annotations intact. The Helm
user needs permission to get the release namespace on upgrades.

Chart 0.1.8 leaves the namespace outside new releases. If an older release
already owns it, the chart keeps it in the manifest and adds
`helm.sh/resource-policy: keep`. This preserves that namespace on uninstall.
A rollback to 0.1.7 restores its old manifest. Upgrade again before uninstalling
a release that owns its namespace.

See the [upgrade and rollback commands](https://github.com/enderdash-com/helm-charts#change-the-agent-version-on-an-existing-release).

## Values

| Value | Default | Description |
| --- | --- | --- |
| `image.repository` | `ghcr.io/enderdash-com/enderdash-agent` | Agent image repository. |
| `image.tag` | `latest` | Agent image tag. |
| `image.pullPolicy` | `Always` | Kubernetes image pull policy. |
| `imagePullSecrets` | `[]` | Image pull secrets for private registries. |
| `agentKeySecret.name` | `enderdash-agent` | Secret containing the Enderdash agent key. |
| `agentKeySecret.key` | `agentKey` | Secret key that stores the agent key value. |
| `rbac.mode` | `cluster-admin` | `cluster-admin` grants full cluster access. `readonly` restricts Enderdash to inventory and log access. |
| `podAnnotations` | `{}` | Extra annotations for the agent Pod. |
| `podLabels` | `{}` | Extra labels for the agent Pod. |
| `podSecurityContext` | See `values.yaml` | Pod security context. |
| `securityContext` | See `values.yaml` | Container security context. |
| `resources` | See `values.yaml` | Container resource requests and limits. |
| `persistence.enabled` | `false` | Use a persistent volume for `/enderdash/data`. |
| `persistence.existingClaim` | `""` | Existing PVC name. |
| `persistence.storageClassName` | `""` | Storage class for a generated PVC. |
| `persistence.accessModes` | `["ReadWriteOnce"]` | Access modes for a generated PVC. |
| `persistence.size` | `1Gi` | Requested storage for a generated PVC. |
| `nodeSelector` | `{}` | Node selector for the agent Pod. |
| `tolerations` | `[]` | Tolerations for the agent Pod. |
| `affinity` | `{}` | Affinity rules for the agent Pod. |
