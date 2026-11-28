# Changelog

## [Unreleased]

- ChatGPT contribution: let Git validate the working tree in both preflight scripts. The POSIX script now accepts linked worktrees, and both scripts stop when Git cannot read repository status.

## [0.1.0] - 2026-11-28

- Initial release: one-time `gh auth login --web`, token/keyring explanation, `gh auth setup-git`, clone/commit/push, PR/release, renamed remotes, `workflow` scope, logout/rotation, and Windows/POSIX preflight scripts.
