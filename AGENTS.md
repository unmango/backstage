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
yarn start   # run the frontend and backend locally
```

`nix build .#image` builds the container image, and `nix run .#image.copyToRegistry` pushes it.

## Dependencies

Yarn's default `enableScripts: false` stands, so a package whose install script the app needs is listed under `dependenciesMeta` in `package.json` with `built: true`.
Today that is only `better-sqlite3`, the local development database.

`nix/package.nix` fetches every package in `yarn.lock` into a fixed-output derivation, so any change to `yarn.lock` needs two files refreshed before the build passes:

```sh
yarn-berry-fetcher missing-hashes yarn.lock > missing-hashes.json
yarn-berry-fetcher prefetch yarn.lock missing-hashes.json  # the new hash in nix/package.nix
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
