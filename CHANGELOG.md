# Changelog

All notable changes to rules_ssh_tui. The format is loosely
[Keep a Changelog](https://keepachangelog.com/) — version headers
mirror the published bazel-registry entries.

## 0.0.5 — public keys from GitHub users

- `ssh-tui-server --github-users <user>,...` (or `GITHUB_USERS`) fetches each
  user's public keys from GitHub at startup and accepts them, next to any
  `authorized_keys` file.

## 0.0.4 — crate labels that resolve in consumers

- `server/BUILD.bazel` used the canonical name of the crates repository, which
  differs in a consuming module. It uses `@ssh_tui_crates` now.

## 0.0.3 — `base_image` alias

- `@rules_ssh_tui//:base_image` re-exports the base image, so `ssh_tui_image`
  works without the consumer pulling anything.

## 0.0.2 — no clash over the base image

- The base image repository is named `ssh_tui_distroless_cc`, so it no longer
  collides with a consumer's `distroless_cc`.
- Dropped the JSON crate lockfile, whose digest never matched in a consuming
  workspace. `Cargo.lock` still pins the crates.

## 0.0.1 — scaffold

- Initial scaffold via `rels scaffold`. No public API yet.
