# Dotfiles Philosophy

## Origin

These dotfiles originated from working in restricted RedHat-based VDI
environments where installing software was difficult or impossible. Tools often
had to be downloaded as binaries or unpacked locally.

That experience shaped the design:

- the base environment must work with very little;
- SSH and production environments must remain first-class;
- convenience tooling must never become a prerequisite;
- the user should understand the Linux system underneath the abstractions.

## Three layers

### Portable core

The portable core consists of Bash, Vim, tmux, Git, SSH and standard Unix tools.
It should remain useful on minimal Linux systems and remote shells.

### Optional shared tooling

Local machines may add fzf, ripgrep, bat, k9s, Neovim, Ghostty, Vicinae, VS
Code, cloud CLIs and other tools for speed and ergonomics. Vim stays the
portable editor; Neovim is the local IDE.

Useful generic tooling belongs in this repository and can be versioned and
shared across machines. These tools improve the workflow but do not define the
portable core. A missing optional tool should result in a clear fallback or a
clear explanation, not an unusable base environment.

### Local context

Machine-specific, employer-specific and secret values belong in local override
files. This includes kubeconfig locations, internal hosts, work aliases,
credentials, signing keys and private repository paths. Local context may
configure shared tooling, but should not be required to understand it.

## Installation profiles

The installer exposes the same distinction operationally:

- `--minimal` links the portable configuration without installing packages or
  desktop, DevOps or editor integrations;
- `--full` installs the complete local workstation and platform-tooling setup;
- no profile flag preserves the full-install behavior for compatibility.

The optional tooling remains in the repository in both cases. The profile only
controls what the installer changes on the machine.

## Shared configuration and local context

The repository contains configuration that is broadly portable and safe to
share. Local override files are deliberately excluded from Git.

Overrides are the correct place for machine-specific settings, personal
experiments, secrets and credentials, employer-specific aliases, paths and
hosts, internal tools, private repositories and work configuration that should
not be coupled to the shared setup.

The shared configuration and tooling should describe Ricardo's durable workflow.
Local overrides should describe where that workflow is currently being used.

## Engineering identity

The repository supports infrastructure and platform engineering:

- building the systems applications run on;
- automating datacenter and Linux infrastructure;
- provisioning and configuring virtual and physical environments;
- operating Kubernetes and application platforms;
- creating tools that help developers build and deploy reliably.

It is not intended for workplace IT, helpdesk work, endpoint management or
office automation.

## Design test

Before adding something, ask:

1. Does this work in a restricted SSH environment?
2. Is the underlying behavior still understandable?
3. Is the dependency optional?
4. Does it improve infrastructure, platform or developer enablement work?
5. Can it degrade gracefully?
6. Is the added complexity worth carrying across machines?
7. Is this generic tooling, or is it only private local context?
