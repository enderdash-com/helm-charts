# Enderdash Helm charts

[![Artifact Hub](https://img.shields.io/endpoint?url=https://artifacthub.io/badge/repository/enderdash)](https://artifacthub.io/packages/search?repo=enderdash)

Helm chart repository for Enderdash.

## Add the repository

```bash
helm repo add enderdash https://charts.enderdash.com
helm repo update
helm search repo enderdash
```

## Choose a deployment

For a new install with a pre-existing namespace, use the [Kustomize guide](https://github.com/enderdash-com/deploy#kubernetes-kustomize). Chart 0.1.7 tries to own the namespace that contains the agent Secret. Helm refuses to install it in a namespace that the release does not own. Do not delete the namespace or transfer its ownership to work around this error.

The default chart grants cluster-wide administrative access. The [example values](examples/agent.yaml) select read-only access, which still permits reading Secrets across the cluster. Review those permissions before you deploy.

## Preview a pinned agent version

The chart version selects the templates. The image tag selects the agent. The default tag is `latest`. Download the example into a new directory to preview agent 2.1.23.

```bash
curl -fsSLo agent.yaml https://raw.githubusercontent.com/enderdash-com/helm-charts/main/examples/agent.yaml
helm template enderdash-agent enderdash/enderdash-agent \
  --namespace enderdash --version 0.1.7 -f agent.yaml
```

The agent reads `agentKey` from the `enderdash-agent` Secret in its own namespace. Keep the key out of the values file. The default `emptyDir` storage does not survive Pod replacement. To use an existing claim, set `persistence.enabled` to `true` and set `persistence.existingClaim` to its name.

## Change the agent version on an existing release

Check the installed chart version and record the last working revision. Back up persistent data before replacing the agent. This example keeps chart 0.1.7 and the existing permission and storage settings.

```bash
helm history enderdash-agent -n enderdash
helm upgrade enderdash-agent enderdash/enderdash-agent \
  -n enderdash --version 0.1.7 --reuse-values --set-string image.tag=2.1.23 --wait
kubectl -n enderdash get pods -l app.kubernetes.io/name=enderdash-agent
```

Check that the intended server is online in Enderdash and receives new data. If the upgrade fails, replace `1` with the working revision number.

```bash
helm rollback enderdash-agent 1 --namespace enderdash --wait
```

A rollback restores the old image reference. If that reference was `latest`, select the last working tag explicitly with `helm upgrade`. Helm does not restore application data. Before uninstalling a legacy release, check whether it owns the namespace. Uninstalling that release can remove everything in the namespace.

## Releasing

Bump `charts/enderdash-agent/Chart.yaml` before publishing a new chart version.
Pushing chart changes to `main` runs chart-releaser, creates a GitHub release,
and updates the GitHub Pages index.

## Contributing and support

Read [the contribution guide](CONTRIBUTING.md) for development and review.
Use [the support guide](SUPPORT.md) for questions and issue routing.
