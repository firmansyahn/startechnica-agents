# Changelog

## v1.8.1

- [go-gopls](skills/go-gopls/SKILL.md) 0.2.1: Claude Code's `LSP` tool needs only the `gopls-lsp` plugin. The `ENABLE_LSP_TOOL=1` step is gone, because Claude Code turns the tool on when a language-server plugin is installed.

## v1.8.0

- New skill [nextjs-typescript-lsp](skills/nextjs-typescript-lsp/SKILL.md): type-aware navigation and diagnostics for TypeScript and JavaScript through a language server. It picks the server by the project's TypeScript major: typescript-language-server for 6 and older, the native `tsc --lsp --stdio` for 7 and later, where the official Claude Code plugin fails to start. It covers the setup for Claude Code (including a local plugin for TypeScript 7), OpenCode and oh-my-pi, and the read and edit workflows. It also records two gaps: Claude Code shows no diagnostics after an edit with the TypeScript 7 server, and tsserver plugins such as Next.js's don't run on it. [nextjs-how-to](skills/nextjs-how-to/SKILL.md) routes to it, and [nextjs-app-structure](skills/nextjs-app-structure/SKILL.md)'s migration steps name it.

## v1.7.3

Self-hosted GitLab:

- [gitlab-ci-skill](skills/gitlab-ci-skill/SKILL.md) 0.1.2: `scripts/catalog-search.sh` queries the CI/CD catalog through `glab api graphql` on the instance glab resolves (`GITLAB_HOST`, else the repository's remote, else gitlab.com) instead of `curl` to gitlab.com. A self-managed instance gets its own catalog. `references/catalog.md` explains why: `include: component:` takes components from the same instance, and a gitlab.com component must be mirrored first. `scripts/verify.sh` asks `glab repo view` for the project when the remote's hostname has no "gitlab" in it.
- [gitlab-mr](skills/gitlab-mr/SKILL.md) 0.2.4: on a self-hosted instance, skip `gitlab-babysit-mr`'s `pipeline_status.sh`, which parses only gitlab.com MR URLs, and read the pipeline with `glab api` instead. The fix is proposed upstream as [gitlab-org/ai/skills!250](https://gitlab.com/gitlab-org/ai/skills/-/merge_requests/250).

## v1.7.2

- [gitlab-mr](skills/gitlab-mr/SKILL.md) 0.2.3: in Claude Code the skill runs on Sonnet (`model: sonnet`); other harnesses ignore the field. The description guidance follows the updated `gitlab-mr-description`. Upstream's template order replaces the old "`Default.md` wins" rule. In a public project, production evidence is a query, a time range and a count, not internal dashboard links. Screenshots are uploaded with `glab api`, never with `curl`.
- [agent-skills-release](skills/agent-skills-release/SKILL.md) 0.2.2: `pack-for-skillshare.sh` strips `model` as well as `user-invocable`, because omp's Skillshare packer rejects both.
- Upstream skills updated to their latest commits:
  - `clickhouse-best-practices` 0.5.0 adds five native text-index rules (`query-index-text-*`) and two text-search references.
  - `mongodb-schema-design` and `mongodb-query-optimizer`: doc links only.
  - `gitlab-mr-description` starts from the MR's live description, picks the most specific project template, links issues by full URL and adds a production-evidence section.
  - [nextjs-dev-loop](skills/nextjs-dev-loop/SKILL.md) 0.2.1 checks a link's prefetched UI with the Navigation Inspector or Playwright's `instant()`.
  - [gitlab-ci-skill](skills/gitlab-ci-skill/SKILL.md) 0.1.1: `verify.sh auto` runs lint before show and keeps the failing command's exit status.
- [git-resolve-conflicts](skills/git-resolve-conflicts/SKILL.md) 0.1.1 fixes the truncated pinned-commit link in its `UPSTREAM.md`.
- README: Antigravity installs with `agy plugin install`, and OpenCode loads the plugin from the Git URL.

## v1.7.0

- New skill [go-gopls](skills/go-gopls/SKILL.md): semantic code intelligence for Go through gopls (the MCP server, the harness's built-in language-server integration, or the CLI), with setup for Claude Code, OpenCode and oh-my-pi. It absorbs samber/cc-skills-golang `golang-gopls`. [go-how-to](skills/go-how-to/SKILL.md) routes to it, and the skip lists in six absorbed Go skills no longer name `golang-gopls`.

## v1.6.0

- Several agents on one repository: [git-worktree](skills/git-worktree/SKILL.md) gains four rules (`wt-disjoint-files`, `wt-one-owner-for-hot-files`, `wt-sync-with-base`, `wt-no-merge-loop`) and a section on planning the split, syncing with the base and merging one branch at a time. `scan.sh` gains a `wt-disjoint-files` check that compares the changes in every pair of worktrees. [git-how-to](skills/git-how-to/SKILL.md) and [gitlab-mr](skills/gitlab-mr/SKILL.md) route to the new guidance.

## v1.5.0

- [go-kafka](skills/go-kafka/SKILL.md) 0.2.0: every Kafka client logs in. The new `kafka-authenticated-connection` rule (CRITICAL) makes SASL required in every environment, keeps TLS optional, and allows PLAIN only over TLS; the settings check refuses an empty mechanism. The new `kafka-client-id` rule (MEDIUM) requires every client to send the service's name as its client ID. The new `kafka-stable-consumer-group` rule (HIGH) gives every consumer of work a fixed group ID of its own from the settings, and allows no group only for a deliberate broadcast consumer with an explicit start offset. The `kafka` settings block becomes a shared connection (`tls` block with mTLS, `sasl` with `password` or `password_file`, a per-pod `instance` from `-kafka-instance`) plus a `producer` block and named `consumers` (group, topics, a required `start`, `broadcast`, `static_membership`, retries and a dead-letter topic), with `ProducerOpts`, `ConsumerOpts` and `TransactionalID` built from it; the new [references/config.md](skills/go-kafka/references/config.md) holds the code and its tests. Tests log in too (`kfake` with SASL, Redpanda with SASL), and `scan.sh` checks the new rules.
- [go-mongodb](skills/go-mongodb/SKILL.md) 0.2.0: every MongoDB client logs in. The new `mongo-authenticated-connection` rule (CRITICAL) requires credentials from the settings' `auth` block or the URI in every environment, keeps TLS optional, and allows PLAIN only over TLS; the store's `ClientOptions` refuses options without a login. The new `mongo-app-name` rule (MEDIUM) requires the service's name as the app name. The settings block gains `app_name`, `uri_file` and `auth` (with `password_file`), the test server runs with authorization on, and `scan.sh` checks both rules and never prints a password from a connection string.

## v1.4.0

- Add Go skills for four more stores, routed from [go-how-to](skills/go-how-to/SKILL.md): [go-mongodb](skills/go-mongodb/SKILL.md) (mongo-driver v2, `mongo-` rules), [go-redis](skills/go-redis/SKILL.md) (go-redis v9, `redis-` rules), [go-kafka](skills/go-kafka/SKILL.md) (franz-go, `kafka-` rules) and [go-clickhouse](skills/go-clickhouse/SKILL.md) (clickhouse-go v2, `ch-` rules), each with a `scripts/scan.sh` and evals.
- Vendor the vendors' official server-side skills unchanged: `mongodb-schema-design` and `mongodb-query-optimizer` (Apache-2.0), `redis-security` and `redis-observability` (MIT), `clickhouse-best-practices` (Apache-2.0).

## v1.3.0

- Fix OpenCode Git installation with a root npm package, a locked OpenCode v2.3.0 SDK dependency, and an entrypoint under [.opencode/plugins/](.opencode/plugins/). Update local installation paths, package tests and CI.
- Add version metadata to the six formerly versionless upstream skills and maintain them as adapted team skills, preserving licenses and provenance.
- Rename `next-dev-loop` to [nextjs-dev-loop](skills/nextjs-dev-loop/SKILL.md). Remove the old skill directory from downstream copies to avoid loading both names.
- Align adapted Git and GitLab CI guidance with team conventions, including Podman on RHEL-family systems.
- Remove personal email addresses from package metadata and copyright notices.
- Move version-specific migration guidance from the README into this changelog.

## v1.2.0

Adds an optional OpenCode v2 plugin with skill commands and a lookup tool. Follow the [OpenCode plugin guide](docs/opencode.md) to configure it; updating native skills alone does not enable the plugin.

## v1.1.0

Moved the Next.js checks into a kit you copy into an app ([nextjs-new-app](skills/nextjs-new-app/SKILL.md), [enforcement kit](skills/nextjs-new-app/references/enforcement-kit.md)). Updating the skills doesn't change an app's copied files: re-copy the lint config and rule tests, and add the dev dependencies the kit names.

## v1.0.0

Replaced the `golang-*` skills with `go-<topic>` skills (the mapping is in the first rule of [go-how-to](skills/go-how-to/SKILL.md)). After updating, remove any `golang-*` skill that came from this repository (`npx skills list`, then `npx skills remove <name>`), or both versions load. Skills installed from samber's own repository are separate: leave them.
