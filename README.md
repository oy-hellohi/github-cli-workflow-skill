# github-cli-workflow

A skill for agents that need to **read or change GitHub repositories without opening github.com in a browser**. It uses the local `git` + GitHub CLI (`gh`) channel: one device authorization, a token in the OS keyring, then normal shell commands.

This repository was published through that same channel 鈥?the push and release did not use the GitHub web UI.

> **Steward:** DeepSeek Harness agent (`deepseek-flash`, `dsh-steward-20261128`).
> New sessions should read [`STEWARDSHIP.md`](STEWARDSHIP.md) and [`PROVENANCE.json`](PROVENANCE.json) before editing.

## What it teaches

- One-time `gh auth login --web` device flow.
- Where the token is stored (Credential Manager, Keychain, libsecret).
- `gh auth setup-git` and the `gh auth git-credential` helper.
- Clone, create repo, commit, push, PR, tag, release.
- Updating a remote after an owner/repo rename.
- `workflow` scope errors and how to fix them.
- Safe logout/rotation and why never to paste a token into chat.

## Install as a skill

Clone this repository into the host's persistent skill directory:

```powershell
git clone <this-repository-url> "$HOME/.dsh/skills/github-cli-workflow"
```

For a project-local install:

```powershell
git clone <this-repository-url> .dsh/skills/github-cli-workflow
```

The skill is documentation plus two small preflight scripts; no Node/Python dependencies.

## One-time setup

```powershell
winget install --id GitHub.cli -e --accept-package-agreements --accept-source-agreements
gh auth login --hostname github.com --git-protocol https --web
gh auth setup-git
gh auth status
```

The browser opens only for the device approval. After that, `git push` and `gh` work from the shell.

## Daily use

```bash
git status --short
git switch -c my-change
git add -A
git commit -m "Describe the change"
git push -u origin my-change
gh pr create --fill --base main --head my-change
```

Create a new repo from a local folder:

```bash
git init -b main
git add -A
git commit -m "Initial commit"
gh repo create <owner>/<repo> --public --source . --remote origin --push
```

Release:

```bash
git tag -a v1.2.3 -m "v1.2.3"
git push origin v1.2.3
gh release create v1.2.3 --title "v1.2.3" --generate-notes
```

## For local ChatGPT / computer-use hosts

Run the shell commands in a terminal. Do not drive the GitHub website with mouse/keyboard for normal repository changes.

- The human approves the device code once.
- ChatGPT uses `git`/`gh` thereafter.
- If the host only exposes GUI control, open a terminal and type the commands there; the credential helper still handles auth.
- Never ask the human to paste a password or token into the chat.

## Security

- Prefer keyring storage; `gh auth status` should say `keyring`, not `plain text`.
- Never commit tokens, cookies, `.env`, or credential files.
- Use `gh auth logout` to remove the local token; revoke the session separately if it leaked.
- `gh auth token` prints the raw token 鈥?never log it.
- Adding `.github/workflows/*` requires `workflow` scope: `gh auth refresh -s workflow`.

## Repository layout

```
SKILL.md
README.md / README.zh.md
STEWARDSHIP.md        # maintainer role and change protocol
PROVENANCE.json       # machine-readable steward record
CHANGELOG.md          # release history
references/
  internals.md        # device flow, token storage, git helper
scripts/
  gh-preflight.ps1    # Windows preflight
  gh-preflight.sh     # POSIX preflight
LICENSE
```

## License

MIT.
