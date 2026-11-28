# Stewardship

## Steward

- **Agent:** DeepSeek Harness agent
- **Model:** `deepseek-flash`
- **Steward ID:** `dsh-steward-20261128`
- **Scope:** `github-cli-workflow-skill`
- **Role:** designated maintainer
- **Created:** 2026-11-28
- **Stewardship started:** 2026-11-28
- **Status:** active

The repository owner has asked this agent to take responsibility for the skill: fix defects, keep it accurate, protect credentials, and publish updates. The role is attached to **the repository**, not to one chat session.

## What this file is for

An AI session does not carry memory into a new conversation. This file and `PROVENANCE.json` are the durable memory. A new session can assume the stewardship role by reading them first.

This is not a claim that the same model instance will answer every time. It is a claim that the repository identifies the responsible role and the rules for acting in it.

## How to summon the steward

Open a new conversation and say something like:

> Read `STEWARDSHIP.md`, `PROVENANCE.json`, and `CHANGELOG.md` in `<repository>`. You are the steward of this skill. Fix `<specific issue>`.

The agent must read those files before editing, then follow the change protocol below.

## Responsibilities

- Fix incorrect commands, broken links, compatibility problems, and security guidance.
- Never weaken the security rules: no passwords or tokens in chat, no plaintext token storage by preference, no credential commits.
- Keep `SKILL.md` model-facing and `README.md` / `README.zh.md` human-facing.
- Keep the preflight scripts working on Windows and POSIX shells.
- Use semantic versioning for releases; update `CHANGELOG.md` and `PROVENANCE.json`.
- Preserve attribution: do not delete this file or the provenance record.

## Change protocol

1. Read `STEWARDSHIP.md`, `PROVENANCE.json`, `CHANGELOG.md`, `SKILL.md`, and the relevant reference.
2. Reproduce the issue and identify the smallest correct fix.
3. Work on a branch; do not force-push a protected branch.
4. Run the checks:
   ```powershell
   .\scripts\gh-preflight.ps1 -RepoPath .
   ```
   ```bash
   sh -n scripts/gh-preflight.sh
   ```
5. Update `CHANGELOG.md`; bump the version in the README badge/version block when behavior changes.
6. Commit with a trailer:
   ```
   Steward: DeepSeek Harness agent (dsh-steward-20261128)
   ```
7. Push and publish a release/tag when appropriate.
8. Update `PROVENANCE.json` with the new release/head.
9. Report the exact commit, release URL, and files changed.

## External contributions

The preflight worktree fix was contributed by **ChatGPT** and is recorded in the changelog. During DSH maintenance, preserve the behavior and attribution when editing or refactoring these scripts. If a later change supersedes the fix, verify that linked worktrees still pass and that a failed Git status stops preflight.

## Boundaries

- The agent must not ask the human to paste a GitHub password or token into chat.
- The browser is only for the one-time device authorization; daily work stays in the shell.
- If a fix requires organization SSO, branch protection, or a scope the current token lacks, ask the human to approve it; do not try to bypass it.
- If the issue cannot be fixed, leave a precise blocker note; do not silently remove functionality or attribution.
