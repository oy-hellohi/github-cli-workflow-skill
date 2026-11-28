param(
  [string]$RepoPath = "."
)

$ErrorActionPreference = "Continue"

Write-Output "== gh =="
$gh = Get-Command gh -ErrorAction SilentlyContinue
if (-not $gh) {
  Write-Output "MISSING: gh is not installed or not on PATH"
  exit 2
}
gh --version

Write-Output "`n== auth =="
gh auth status
if ($LASTEXITCODE -ne 0) {
  Write-Output "NOT_AUTHENTICATED: run 'gh auth login --web'"
  exit 3
}

Write-Output "`n== git credential helper =="
$helper = git config --global --get-all credential.https://github.com.helper
if ([string]::IsNullOrWhiteSpace(($helper | Out-String))) {
  Write-Output "MISSING: run 'gh auth setup-git'"
} else {
  $helper
}

Write-Output "`n== repo =="
# ChatGPT contribution: use Git status to validate the working tree.
git -C $RepoPath status --short --branch
if ($LASTEXITCODE -ne 0) {
  Write-Output "REPO_STATUS_FAILED: $RepoPath"
  exit 4
}
git -C $RepoPath remote -v
git -C $RepoPath log --oneline -5

Write-Output "`nOK"
