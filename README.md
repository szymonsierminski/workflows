# workflows

Reusable GitHub Actions workflows (`on: workflow_call`) shared by my repositories: a secret scan, a
workflow lint, Terraform checks and a sops shape check. They take no secrets and need no
credentials; every action is pinned to a commit and every downloaded tool to a version and checksum.

Public on purpose: Dependabot in a repository that calls these can only read their tags (and so move
its pins) when this repository is readable. Nothing here is specific to any project or account.

## Workflows

| Workflow | What it checks | Inputs |
|---|---|---|
| `gitleaks.yml` | gitleaks over the whole git history; a `.gitleaks.toml` in the caller is picked up | none |
| `actions-lint.yml` | actionlint, then zizmor (offline, medium severity and above) over `.github/` | none |
| `terraform-check.yml` | per root: `fmt -check`, `init -backend=false` (lock file read-only when present), `validate`, tflint (bundled ruleset); reports every failing root | `roots` (required, whitespace-separated), `terraform-version` (default `1.15.6`), `tflint` (default `true`) |
| `sops-encrypted.yml` | every tracked `*.sops.yaml`/`*.sops.yml` is sops-encrypted: metadata, MAC, an age recipient, every value `ENC[...]`; nothing is decrypted | `require` (default `false`: `true` also fails when no such file is tracked) |

`terraform-check`: list root modules only. A module that declares `configuration_aliases` cannot be
validated alone.

The sops check also runs locally: `bin/check-sops-encrypted` from a checkout of this repository, run
inside the repository to check (`REQUIRE_SOPS=true` as for `require`). It and the copy inlined in
`sops-encrypted.yml` are kept identical; CI compares them.

## Calling them

```yaml
name: ci
on:
  push: { branches: [main] }
  pull_request:
permissions:
  contents: read
jobs:
  gitleaks:
    permissions: { contents: read }
    uses: szymonsierminski/workflows/.github/workflows/gitleaks.yml@<40-hex commit> # vX.Y.Z
  actions-lint:
    permissions: { contents: read }
    uses: szymonsierminski/workflows/.github/workflows/actions-lint.yml@<40-hex commit> # vX.Y.Z
  terraform:
    permissions: { contents: read }
    uses: szymonsierminski/workflows/.github/workflows/terraform-check.yml@<40-hex commit> # vX.Y.Z
    with:
      roots: infra
```

Pin the commit a tag points to, with the tag as a comment, never a branch. With a `github-actions`
entry in the caller's `.github/dependabot.yml`, Dependabot moves the commit and the comment when a
new tag appears.

## Versions

Tags `vX.Y.Z`, annotated, never moved or deleted. A removed or renamed input, or a check that now
fails where it passed, is a new major version; a new optional input or a tool bump that changes no
result is minor; fixes are patches.

## Security

- No workflow here declares `secrets:` or reads one, and none ever will: a caller must be able to
  run them on any branch without exposing anything.
- Inputs reach shell code through `env:`, never through `${{ }}` inside `run:`.
- Each job asks for `contents: read` only; the checkout keeps no credentials.
- A change lands through a pull request with this repository's CI green (it runs every workflow
  here on this repository).
