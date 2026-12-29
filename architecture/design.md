# Workspace design decisions

## Git authentication in the VS Code Dev Container

**Decision proposed for review** — Treat Git authentication as a separate permission when reviewing container isolation. Keep private keys on the host and review changes before pushing, as described in [environment.md](../environment.md#security-aspects).

The [container configuration](../.devcontainer/devcontainer.json) does not explicitly mount the host SSH key directory. VS Code Dev Containers can still make host credentials available to processes inside the container.

| Transport | How Git authenticates | What the container can access |
| --- | --- | --- |
| SSH | VS Code can automatically forward a running host SSH agent. The SSH client asks the agent to sign an authentication challenge. | A process with socket access can request signatures subject to agent restrictions. The private key stays on the host. |
| HTTPS | Git can ask the host credential helper through VS Code for credentials matching the remote. | The helper may return a token to the Git process. Keep credentials out of logs, remote URLs and tracked files. |

A tool or AI agent running Git in the container may therefore act under the developer's identity. GitHub still checks repository permissions and branch rules. The review step is a workflow convention unless enforced separately.

### Check a running session

Run these checks in the VS Code container terminal. They do not print credentials or contact GitHub.

```sh
if test -S "${SSH_AUTH_SOCK:-}"; then echo "SSH agent socket present"; fi
if git config --get-regexp '^credential(\..*)?\.helper$' >/dev/null; then echo "Git helper configured"; fi
```

These checks identify possible authentication paths. They cannot establish whether a usable key or token exists, whether GitHub permits a push, or whether other authentication paths are available. The runtime settings have not been verified.

[VS Code documentation on sharing Git credentials](https://code.visualstudio.com/remote/advancedcontainers/sharing-git-credentials)
