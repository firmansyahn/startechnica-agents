# Upstream

Vendored from MongoDB's official agent skills: https://github.com/mongodb/agent-skills/tree/967cbea1a51e6b9387304e1e88ebf57151207c70/skills/mongodb-query-optimizer

- Commit: `967cbea1a51e6b9387304e1e88ebf57151207c70` (2026-11-25)
- License: Apache-2.0, MongoDB, Inc. (the repository's `LICENSE`, copied here as `LICENSE`)
- Local changes: none. The repository's licence file is copied into this folder, since upstream keeps one licence at the repository root. Team conventions that differ (indexes are created by the service's index declarations or a reviewed migration, never by an agent through MCP; the Go driver) live in the team skill `go-mongodb`, not here.

To update: replace this folder with upstream's `skills/mongodb-query-optimizer` at a newer commit, copy the repository's `LICENSE` in again, keep this file, update the commit above, and re-read `go-mongodb` ("Team decisions") for anything that now differs.
