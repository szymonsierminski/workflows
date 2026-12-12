# CLAUDE.md

Public repository of reusable GitHub Actions workflows, called by my private repositories. Read
`README.md` first.

## Rules for agents

- **Public.** Nothing private goes in, in files, commit messages or PR text: no account ids,
  hostnames, project or person names, e-mail addresses, repository names other than this one, and
  no details of the private infrastructure. Write generically.
- **No secrets, ever.** No workflow declares `secrets:` or reads `secrets.*`/`vars.*`; inputs go into
  shell code through `env:` only. A change that seems to need a secret belongs in the calling
  repository, not here.
- Pin every action to a full commit SHA with the version as a comment, every downloaded tool to a
  version and a sha256 written in the workflow.
- `bin/check-sops-encrypted` and the inline copy in `sops-encrypted.yml` stay identical except the
  `cd` line: change both; CI compares them.
- Versions: README, "Versions". The owner creates and pushes tags; an agent proposes the next one.
- Credentials: `GH_TOKEN="$(gh auth token -u szymonsierminski)" gh …`, never `gh auth switch`.
  `git push` reaches GitHub as `szymonsierminski` only through this checkout's local credential helper.
  An agent does not push, tag on the remote, or merge: those are handed to the owner as one command.
- Before handing over: `shellcheck --severity=style bin/*`, `terraform fmt -check -recursive .` and a
  `terraform -chdir=tests/terraform validate` after `init -backend=false`, and the inline/script
  comparison from `ci.yml`.
- Commits end with the `Co-Authored-By` line of the model that wrote them.
