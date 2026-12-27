# Contribute to helm-charts

Contributions can fix behavior, improve documentation, or add focused tests.

## Before you start

Read [the support guide](SUPPORT.md) for questions and issue routing.
Search existing issues and pull requests. Discuss larger API, architecture, or dependency changes before implementation.

Work from `main` and target that branch in your pull request.
Keep each change focused. Avoid unrelated formatting and dependency updates.

## Prepare a checkout

Install Bash, Helm 3 and yq v4. You need a cluster only for runtime verification.

Run the commands below from the repository root unless a command names another directory.

## Repository layout

- `charts/enderdash-agent/`: chart templates, values, and metadata.

## Verify your change

```bash
bash scripts/check-charts.sh
```

The script checks the schema, default permissions, the [pinned read-only example](examples/agent.yaml), the Secret reference, temporary storage, a persistent claim, and a previous agent image. It verifies that a fresh install leaves the namespace and Secret outside the release. Local rendering cannot exercise the namespace lookup on upgrade.

For changes to an installation or upgrade, use a disposable cluster. Test both a namespace that you created and one managed by a previous release. Record the namespace and Secret UIDs, upgrade, roll back and check the UIDs again. After uninstalling the test release, verify that the intended data remains. Test Pod startup and fresh dashboard data separately.

Run the relevant checks before review. State the command and result in the pull request.
If a check cannot run, explain the missing dependency or service. Do not claim it passed.
Keep generated artifacts consistent with their source and review their diff.

## Style and documentation

Follow the existing code conventions and repository formatter. Keep commit hooks enabled.
Add focused tests for changed logic when practical. Avoid tests that only assert source strings.
Update documentation when commands, APIs, configuration, or expected behavior change.
Keep examples small and reproducible. Preserve exact identifiers, commands, and error messages.

## Open a pull request

Explain the problem and resulting behavior. Link related issues without a placeholder issue number.
Include Helm lint/template results and upgrade evidence when required. Explain chart version, values, and RBAC changes.
Include commands and results. State any runtime checks that remain necessary.
Respond to review with a correction or concrete evidence.

Use Conventional Commits: `type(scope): description`, for example `docs(contributing): explain local validation`.
Use a meaningful scope, or omit it. Keep the subject concise and imperative.
Add a body when the reason or compatibility impact is not obvious.

For vulnerabilities, follow [the security reporting instructions](SECURITY.md).
Remove credentials and private data from examples, logs, and screenshots.
