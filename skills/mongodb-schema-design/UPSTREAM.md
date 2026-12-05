# Upstream

Vendored from MongoDB's official agent skills: https://github.com/mongodb/agent-skills/tree/967cbea1a51e6b9387304e1e88ebf57151207c70/skills/mongodb-schema-design

- Commit: `967cbea1a51e6b9387304e1e88ebf57151207c70` (2026-11-25)
- License: Apache-2.0, MongoDB, Inc. (the repository's `LICENSE`, copied here as `LICENSE`)
- Local changes: none. The repository's licence file is copied into this folder, since upstream keeps one licence at the repository root. Team conventions that differ (the Go driver, indexes declared in code, tests against a real server, no MCP writes from an agent) live in the team skill `go-mongodb`, not here.

To update: replace this folder with upstream's `skills/mongodb-schema-design` at a newer commit, copy the repository's `LICENSE` in again, keep this file, update the commit above, and re-read `go-mongodb` ("Team decisions") for anything that now differs.
