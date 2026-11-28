# AGENTS.md

## Repository purpose

This repository contains Ricardo's portable, minimal Unix-oriented dotfiles.

The goal is to provide a dependable working environment across restricted
Linux or RedHat-like SSH environments, Fedora systems, macOS development
machines and virtualized test environments. The repository should make a
machine comfortable without making it dependent on non-standard tools.

## User profile

Ricardo is an Infrastructure and Platform Engineer focused on building and
automating the infrastructure that applications run on.

Relevant areas include Linux systems, datacenter and infrastructure automation,
bare metal and virtualization, networking and storage, Kubernetes and
container platforms, Ansible and Python automation, GitOps, CI/CD,
infrastructure-as-code, developer enablement and platform tooling.

Developer tooling is relevant when it helps developers build, test, debug or
deploy software faster and more reliably.

Azure is a current work context, not Ricardo's primary identity or
specialization. Prefer cloud-agnostic concepts and tooling unless Azure is
explicitly required.

Out of scope unless explicitly requested: workplace IT, helpdesk and end-user
support, endpoint or laptop management, Microsoft 365/Teams/SharePoint
administration, office automation and generic business-IT workflows.

## Core philosophy

Prefer:

1. Minimal dependencies.
2. Standard Unix and Linux tools.
3. Explicit and understandable commands.
4. Portable solutions that work over SSH.
5. Graceful degradation when optional tools are unavailable.
6. Small composable scripts over large frameworks.
7. Configuration that can be inspected and debugged manually.
8. Reversible changes and backups.
9. A clear separation between shared configuration and local overrides.

Optional tools such as fzf, ripgrep, bat, k9s, Ghostty, Vicinae, cloud CLIs
and IDE extensions are welcome in this repository as shared platform and
developer tooling. They may accelerate local workflows, but must not be
required for understanding or operating the portable core.

Shortcuts may reduce typing, but must not hide the underlying system.

## Shared tooling versus local context

Keep useful, generic tooling in the repository when it supports infrastructure,
platform engineering or developer enablement. Do not move a tool to a local
override merely because one employer currently uses it.

The shared repository may define generic behavior such as Kubernetes helpers,
fzf integration, tmux workflows and Git conditional includes. Local overrides
should provide only the context and values that must remain private or
machine-specific.

## Shared configuration and local overrides

Files committed to this repository must be broadly portable and safe to share.

Local override files such as `.bashrc.local`, `.vimrc.local`,
`.tmux.local.conf` and `.tmux.after.conf` are intentionally outside the
repository. They are for machine-specific, personal, secret or employer-related
configuration that should not become part of the shared dotfiles.

This includes work aliases, company paths, internal hosts, employer-specific
tooling, credentials, tokens, certificates, private repositories and local
experiments. Do not copy such configuration into the repository merely because
it is useful on one machine.

When a local setting becomes generally useful, extract the portable part into
the shared configuration and keep employer- or machine-specific values in the
local override.

## Change guidelines

When changing this repository:

- Keep the portable core usable with Bash, Vim, tmux, Git, SSH and standard Unix
  tools.
- Do not add a dependency merely for convenience.
- Explain why a new dependency is necessary and whether it is optional.
- Prefer feature detection and guarded configuration.
- Preserve existing local override mechanisms.
- Avoid changing default behavior merely to support one workstation or employer.
- Keep installation idempotent and protect existing files with backups.
- Keep `--minimal` suitable for restricted environments and `--full` suitable
  for a complete local workstation setup.
- Do not turn the repository into a full workstation provisioning framework
  unless explicitly requested.

## Tool selection

For local navigation and search, use standard tools as the fallback and use
`rg`, `fzf` and `bat` as optional accelerators. Scripts must still fail clearly
or degrade gracefully without them.

For infrastructure and platform work, prefer Linux-native, SSH-friendly and
cloud-agnostic solutions. Consider Ansible, Python, shell, Kubernetes, Helm,
GitOps and IaC where appropriate. Do not assume a desktop environment, root
access or a specific cloud.

## Validation

Before completing a change, validate proportionally:

- shell scripts: `bash -n` and `shellcheck` when available;
- Vim and tmux configuration: check parsing or syntax where practical;
- JSON/TOML: parse or format when suitable;
- installer changes: test `--dry-run`;
- confirm that optional dependencies remain optional;
- inspect `git diff` and `git status`.

Do not install packages, alter the user's system or modify unrelated files merely
to validate a change.

## Documentation

Keep `README.md` focused on installation and daily use. Put rationale and
architectural decisions in `docs/PHILOSOPHY.md`. Do not duplicate the same
policy in multiple files.
