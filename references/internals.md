# How the no-browser GitHub channel works

This note explains the mechanism so an agent can reason about failures instead of blindly retrying browser flows.

## 1. Device authorization is the only browser step

`gh auth login --web` starts the OAuth **device authorization grant**:

1. `gh` asks GitHub for a device code and a user code.
2. `gh` prints the code and opens `https://github.com/login/device`.
3. The human signs in and approves the GitHub CLI application.
4. `gh` polls GitHub until the device code is approved.
5. GitHub returns an OAuth access token to `gh`.
6. `gh` stores the token in the OS credential store.

The agent never sees the password. The human only approves a code. After step 5, no browser is required for normal git/gh operations.

## 2. Where the token lives

| OS | Default storage | Notes |
|---|---|---|
| Windows | Credential Manager | `gh auth status` usually shows `(keyring)` |
| macOS | Keychain | `(keyring)` |
| Linux | Secret Service / libsecret | `(keyring)` when available |
| Any | plaintext file | shown as `plain text`; treat as exposed |

The token is not in the repository. Do not copy it into a `.env`, README, chat, or commit.

## 3. How `git push` uses the token

`gh auth setup-git` configures a git credential helper that calls:

```
gh auth git-credential
```

Check:

```bash
git config --global --get-all credential.https://github.com.helper
```

When git needs credentials for `https://github.com`, it asks this helper. The helper reads the token from the keyring and returns it to git. That is why `git push` works without a browser after the one-time login.

If the helper is missing, git falls back to a terminal prompt or a hanging credential dialog. That is the usual cause of "push hangs".

## 4. Scopes

Default `gh auth login` asks for the scopes needed by the CLI, typically:

- `repo` — read/write repositories
- `read:org` — read organization membership
- `gist` — gists

`workflow` is separate. A token without `workflow` cannot create or update `.github/workflows/*`. Fix:

```bash
gh auth refresh -s workflow
```

This may require one more device approval. It does not require switching to the web UI for editing files.

## 5. Token lifetime and revocation

Tokens can expire or be revoked by the account/org policy. Symptoms:

- `gh auth status` says not logged in;
- `git push` returns 403/401;
- `gh` asks for authentication again.

Fix: repeat `gh auth login --web`. If a token leaked, also revoke the session in GitHub Settings → Applications.

`gh auth logout` removes the local credential. It does not necessarily revoke the server-side token; revoke that separately if needed.

## 6. Why not browser automation?

The GitHub web UI is a moving target: layout changes, 2FA, CAPTCHA, and organization SSO all add failure modes. The CLI path is:

- deterministic exit codes;
- machine-readable output (`gh ... --json`);
- no screen-coordinate fragility;
- no need to keep a browser profile alive;
- auditable git history.

Use the browser only for the device approval or a setting that has no API/CLI equivalent.

## 7. Headless / CI

Do not run `--web` on a headless runner. Provide a token from the host's secret store:

```bash
printf '%s' "$GH_TOKEN" | gh auth login --with-token
```

`GH_TOKEN` must come from a secret manager or environment injection, never from a prompt or a committed file. `gh auth status` is safe to log; `gh auth token` prints the raw token and must not be logged.
