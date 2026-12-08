# AGENTS.md

This file provides guidance to AI agents when working with code in this repository.

## Overview

The Backstage developer portal served at `backstage.thecluster.io`.
It holds the Backstage app, built into a container image with nix2container and published as `ghcr.io/unmango/backstage`.
The Helm chart lives in `unmango/charts`, and the deployment in `UnstoppableMango/the-cluster`.

## Commands

Every tool comes from the Nix dev shell.
Run `direnv allow` once, or prefix commands with `nix develop -c` when the shell is not loaded.

```sh
make build   # nix build .#
make check   # nix flake check
make fmt     # nix fmt (treefmt)
make update  # nix flake update
```

## Agent skills

### Issue tracker

Issues are tracked in this repo's GitHub Issues, through the `gh` CLI.
See `docs/agents/issue-tracker.md`.

### Triage labels

The five default triage labels, each named after its role: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`.
See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `CONTEXT.md` and `docs/adr/` at the repo root.
See `docs/agents/domain.md`.
