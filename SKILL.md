---
name: github-cli-workflow
description: Use when an agent must read or change GitHub repositories from a local shell without opening github.com in a browser. Covers one-time GitHub CLI device login, keyring/credential-store tokens, git credential setup, clone/commit/push, pull requests, releases, workflow scope, renamed remotes, and safe token handling. Prefer this over browser automation for GitHub edits.
version: 0.1.0
summary: Use local git + GitHub CLI to read or change repositories without the GitHub web UI. One-time device auth, keyring token, daily commits, PRs, releases, and safe logout.
tags:
  - github
  - git
  - cli
  - devops
  - automation
keywords:
  - github cli
  - gh auth login
  - git push without browser
  - github token keyring
  - pull request
  - release
use_cases:
  - An agent needs to commit and push a repository from a terminal.
  - An agent must open a PR or create a release without browser automation.
  - A user wants to teach a local agent to authenticate with gh securely.
---

# GitHub CLI Workflow

Do GitHub work through **local `git` + `gh`**, not by clicking the GitHub website. The browser is needed at most once: the human approves a device login. After that, the CLI token is stored by the OS credential store and `git push` works headlessly.

```
one-time device auth -> token in keyring -> gh auth setup-git -> git/gh commands
```

This is the same channel used to publish this repository. No GitHub web UI was opened during the push/release.

## Stewardship

This repository is maintained by the **DeepSeek Harness agent** (`deepseek-flash`, steward ID `dsh-steward-20261128`). A new session should read `STEWARDSHIP.md`, `PROVENANCE.json`, and `CHANGELOG.md` before editing, then follow the change protocol. The stewardship role is attached to the repository; it is the durable memory across conversations. Do not remove the stewardship files or attribution.

## Non-negotiable rules

- **Never ask for a GitHub password in chat.** Use `gh auth login --web` and let the human approve the device code.
- **Never paste a token into a prompt, commit, README, or shell history.** Prefer the OS keyring. If a token must be supplied, read it from a secret manager or environment variable, never from chat.
- **Do not commit `.env`, tokens, cookies, or credential files.**
- **Do not use browser automation to click GitHub's UI when `git`/`gh` can do the same operation.** Reserve browser use for the initial device authorization or a UI-only setting.
- **Check before overwriting.** `git status`, the current branch, and the remote are cheap; force-push is not.
- **Respect branch protection.** If `main` is protected, open a PR instead of forcing a push.

## Phase 1 — one-time setup

### Install `gh`

Windows:

```powershell
winget install --id GitHub.cli -e --accept-package-agreements --accept-source-agreements
```

macOS:

```bash
brew install gh
```

Linux: use the distribution package or the official instructions at <https://cli.github.com/>.

Verify:

```bash
gh --version
```

### Authenticate once

```bash
gh auth login --hostname github.com --git-protocol https --web
```

What happens:

1. `gh` prints a one-time code and opens (or asks you to open) `https://github.com/login/device`.
2. The human signs in and approves **GitHub CLI**.
3. `gh` receives an OAuth token and stores it in the OS credential store:
   - Windows: Credential Manager
   - macOS: Keychain
   - Linux: Secret Service/libsecret, or a plaintext file if no keyring is available
4. The token is now available to `gh` and to `git` after the next step.

Check:

```bash
gh auth status
```

Expected shape:

```
github.com
  ✓ Logged in to github.com account <account> (keyring)
  - Active account: true
  - Git operations protocol: https
  - Token scopes: 'gist', 'read:org', 'repo'
```

If it says `plain text` instead of `keyring`, treat the token as exposed and move it to a secure store or re-authenticate on a machine with a keyring.

### Wire git's credential helper

```bash
gh auth setup-git
```

Verify:

```bash
git config --global --get-all credential.https://github.com.helper
```

You should see a helper that invokes `gh auth git-credential`. Now ordinary `git push`/`git fetch` use the stored token without a browser.

## Phase 2 — preflight any repo

Run from the repository root:

```bash
git status --short
git branch --show-current
git remote -v
git log --oneline -5
gh auth status
```

For a one-shot Windows check, use:

```powershell
.\scripts\gh-preflight.ps1 -RepoPath .
```

Do not edit until you know:

- the current branch;
- whether the working tree is dirty;
- which remote is `origin`;
- whether the authenticated account can write to that repo.

## Phase 3 — daily operations

### Clone

```bash
gh repo clone <owner>/<repo>
cd <repo>
```

### Create a new repository from a local folder

```bash
git init -b main
git add -A
git commit -m "Initial commit"
gh repo create <owner>/<repo> --public --source . --remote origin --push
```

Use `--private` for a private repo. If the repo already exists, do not run `repo create`; add the remote manually:

```bash
git remote add origin https://github.com/<owner>/<repo>.git
git push -u origin main
```

### Commit and push

```bash
git add -A
git commit -m "Describe the change"
git push
```

First push of a new branch:

```bash
git push -u origin <branch>
```

### Pull request

```bash
git switch -c <branch>
git add -A
git commit -m "Describe the change"
git push -u origin <branch>
gh pr create --fill --base main --head <branch>
```

Add reviewers/labels with `--reviewer` and `--label` if needed.

### Release

```bash
git tag -a v1.2.3 -m "v1.2.3"
git push origin v1.2.3
gh release create v1.2.3 --title "v1.2.3" --generate-notes
```

### Renamed owner or repository

GitHub redirects the old URL, but update it explicitly:

```bash
git remote set-url origin https://github.com/<new-owner>/<repo>.git
git fetch origin
git branch --set-upstream-to=origin/main main
```

Verify with:

```bash
git ls-remote --heads origin
```

## Phase 4 — scopes

The default token usually has `repo`, `read:org`, and `gist`. Adding or updating `.github/workflows/*` requires the `workflow` scope.

Symptom:

```
refusing to allow an OAuth App to create or update workflow
`.github/workflows/...` without `workflow` scope
```

Fix (one more human approval, then no browser again):

```bash
gh auth refresh -s workflow
gh auth status
```

Do not try to force-push around this; the server rejects it by design.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `gh: command not found` | CLI not installed / not on PATH | install `gh`, reopen the shell |
| `You are not logged into any GitHub hosts` | no token | `gh auth login --web` |
| `git push` hangs or asks for a password | credential helper not configured | `gh auth setup-git` |
| `workflow` scope error | token lacks scope | `gh auth refresh -s workflow` |
| `remote: Permission to ... denied` | wrong account or no write access | `gh auth status`, `gh auth switch` |
| push rejected on `main` | branch protection | create a branch and open a PR |
| old owner/repo URL redirects | repo renamed | `git remote set-url origin ...` |
| token expired/revoked | session policy | re-run `gh auth login --web` |
| keyring unavailable | headless Linux | configure libsecret, or use a token from a secret manager via `gh auth login --with-token` (never chat) |

## Security and logout

Check which account is active:

```bash
gh auth status
```

Switch accounts:

```bash
gh auth switch
```

Remove the local token:

```bash
gh auth logout
```

`gh auth logout` removes the local credential. If the token may have leaked, also revoke the session in GitHub Settings → Applications.

Rotate credentials after:

- pasting a token anywhere public;
- using `--insecure-storage`;
- losing a laptop or backup that contained the profile.

## Agent/backend notes

- **Shell-first.** If you have a terminal tool, run `git`/`gh` there. Do not open `github.com` and click the UI.
- **One browser moment.** Only the initial `gh auth login --web` needs the human's browser. The human approves the code; the agent never handles the password.
- **ChatGPT / computer-use hosts.** Use the same shell commands. If the host only exposes GUI control, open a terminal and type the commands rather than driving the GitHub website; the credential store still does the authentication.
- **CI/non-interactive.** Do not use `--web`; provide a token from the host's secret store to `gh auth login --with-token` via stdin. Never echo it.
- **No secrets in output.** `gh auth status` is safe (it masks the token); `gh auth token` prints the raw token and should not be used in logs.

## Files

- `STEWARDSHIP.md` — maintainer role, change protocol, boundaries.
- `PROVENANCE.json` — machine-readable steward/release record.
- `CHANGELOG.md` — release history.
- `references/internals.md` — device flow, token storage, git credential helper.
- `scripts/gh-preflight.ps1` / `.sh` — preflight checks.

## Verification checklist

- [ ] `gh --version` works.
- [ ] `gh auth status` shows the intended account and `keyring`.
- [ ] `gh auth setup-git` completed.
- [ ] `git remote -v` points to the intended owner/repo.
- [ ] The change is committed on a branch (not force-pushed to a protected branch).
- [ ] `git push` succeeded without a browser prompt.
- [ ] PR/release URL returned by `gh` is correct.
- [ ] No token, password, or personal credential is in the repo or transcript.
