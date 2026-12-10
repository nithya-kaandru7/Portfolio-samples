# 06 — Azure DevOps / CI/CD

**Skills:** Azure DevOps, CI/CD, build, test, publish

## Files

- `azure-pipelines.yml` — trigger on `main`, restore, build, test, publish artifact. Runs on `windows-latest` with .NET 8.

## What this proves

- A pipeline that fails fast: restore → build → test → publish, in that order
- No secrets in the repo — connection strings and keys come from pipeline variables / Key Vault
- A releasable artifact, not just a build — the `drop` artifact is what a release pipeline would deploy
