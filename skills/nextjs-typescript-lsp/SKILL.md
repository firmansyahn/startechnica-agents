---
name: nextjs-typescript-lsp
description: "Use when navigating or changing TypeScript or JavaScript code (a Next.js app or any other) and the question is about types, not text: go to a definition, find every reference or implementation before changing an export, trace callers, search a symbol by name, read a type on hover, get diagnostics after an edit. Covers picking the language server by the project's TypeScript major (typescript-language-server over tsserver for TypeScript 6 and older, the native `tsc --lsp --stdio` server for TypeScript 7 and later), wiring it in Claude Code (the LSP tool and the typescript-lsp plugin, or a local plugin for TypeScript 7), OpenCode and oh-my-pi, the read and edit workflows, and the gaps: Claude Code gets no automatic diagnostics from the TypeScript 7 server, and tsserver plugins such as Next.js's don't run on it. Not for moving folders (nextjs-app-structure), version upgrades (nextjs-upgrade) or checking behaviour in the running app (nextjs-dev-loop)."
user-invocable: true
license: MIT
compatibility: Designed for Claude Code, Codex, OpenCode, oh-my-pi or similar harness, and for TypeScript or JavaScript projects with a tsconfig.json or jsconfig.json. Needs typescript-language-server (6.x, Node 22.22.2 or later) for TypeScript 6 and older, or the project's own TypeScript 7 or later.
metadata:
  author: firmansyahn
  version: "0.1.0"
---

# TypeScript language server: semantic code intelligence (team)

**Principle:** Ask the type checker, not the text, and ask the same TypeScript the project compiles with: a server running another major answers with another checker.

Related: [nextjs-app-structure](../nextjs-app-structure/SKILL.md) (moving folders and updating imports), [nextjs-upgrade](../nextjs-upgrade/SKILL.md) (TypeScript and Next.js version bumps), [nextjs-package-manager](../nextjs-package-manager/SKILL.md) (Yarn for every project command), [nextjs-dev-loop](../nextjs-dev-loop/SKILL.md) (checking behaviour in the running app), [go-gopls](../go-gopls/SKILL.md) (the same tools for Go).

Details: [references/servers.md](references/servers.md) (the two servers, their options and limits), [references/harnesses.md](references/harnesses.md) (the setup in Claude Code, OpenCode and oh-my-pi).

## Team decisions

1. **The project's own tooling answers first where it exists.** If `AGENTS.md` or `CLAUDE.md` names a code-graph or impact-analysis tool, run it for the blast radius before changing an export; the language server then resolves types, references and call sites.
2. **Wiring a server is the user's choice, not a side effect of a task.** Installing `typescript-language-server`, installing or writing a harness plugin, or turning on a harness's LSP setting changes the user's machine or settings: show the snippet from [references/harnesses.md](references/harnesses.md) and ask first, and don't add any of it to the repository unless the user asks. When no server is reachable, carry on with `yarn typecheck` (or `yarn tsc --noEmit` from `<app-root>`) and careful search, and say which checks did not run.
3. **The server follows the project's TypeScript major.** Read it from `<app-root>` (`yarn tsc --version`, or `version` in `node_modules/typescript/package.json`):
   - **TypeScript 6 or older:** `typescript-language-server --stdio`. It wraps tsserver and loads the project's own `node_modules/typescript`.
   - **TypeScript 7 or later:** the native server, `tsc --lsp --stdio`, run from the project's own install. `typescript-language-server` refuses to start there ("provides no tsserver.js"), and pointing it at a separate TypeScript 6 gives TypeScript 6's answers, not the compiler's.
4. **The server binary is a machine tool, not a dependency.** `typescript-language-server` is installed once per machine, the way the user installs global tools (its documented command is `npm install -g typescript-language-server`); it never goes into the app's `package.json`. Everything the project runs still goes through Yarn ([nextjs-package-manager](../nextjs-package-manager/SKILL.md)). The TypeScript 7 server needs no install: it is the project's own `typescript`.
5. **Diagnostics come from the server only for the files it has open.** An edit can break a file nobody opened, and in Claude Code the TypeScript 7 server sends no diagnostics after an edit at all (it only answers pull requests; see [references/servers.md](references/servers.md#diagnostics-are-pull-only)). So after each round of edits run `yarn typecheck`, and before calling the change done run it with the lint and the related tests, the same checks CI runs ([nextjs-deploy](../nextjs-deploy/SKILL.md)).
6. **Find every reference before changing an export, then change every site in the same edit.** Claude Code's `LSP` tool is read-only: it finds, it doesn't rename. Where the harness can rename through the server (oh-my-pi's `rename` and `rename_file`), prefer that to hand edits and to search and replace, and treat a refused rename as a real conflict.
7. **Generated code is regenerated, not edited.** Types from the API document (`yarn gen:api`) and Next.js route types (`yarn next typegen`) are rebuilt by their generators; a diagnostic in a generated file, or about route props, is a sign to regenerate and re-check, not to patch the output.

## Which server

| Project's TypeScript | Server | Command | What runs the checks |
|---|---|---|---|
| 6.x or older | [typescript-language-server](https://github.com/typescript-language-server/typescript-language-server) 6.x | `typescript-language-server --stdio` | the project's `node_modules/typescript/lib/tsserver.js` |
| 7.x or later | the native server in `typescript` | `tsc --lsp --stdio` (from `<app-root>/node_modules/typescript/bin/tsc`) | the same native checker as `yarn tsc` |
| Deno project (`deno.json`) | `deno lsp` | `deno lsp` | Deno's own TypeScript |

A TypeScript 7 project that also keeps TypeScript 6 for tools that need its API (`@typescript/typescript6`, which provides `tsc6`) still uses the native server: the compatibility package ships no `tsserver.js`. Embedded-language projects (Vue, Svelte, Astro, MDX) stay on TypeScript 6 and its tooling for now. Details and options: [references/servers.md](references/servers.md).

## Reaching the server

Each harness reaches the server its own way; [references/harnesses.md](references/harnesses.md) has the settings.

| Harness | TypeScript 6 or older | TypeScript 7 or later | Diagnostics after an edit |
|---|---|---|---|
| Claude Code | the `typescript-lsp@claude-plugins-official` plugin; the `LSP` tool | a local plugin whose `.lsp.json` runs the project's `tsc --lsp --stdio` | yes with TypeScript 6; **none** with TypeScript 7: run `yarn typecheck` |
| OpenCode | the built-in `typescript` server, on with `"lsp": true` | a custom `lsp` entry running `tsc --lsp --stdio` | from the built-in integration |
| oh-my-pi | the built-in `typescript-language-server` | the built-in `typescript-native`, picked automatically | yes, and the `lsp` tool's `diagnostics` action |
| anything else | `yarn typecheck` and search | `yarn typecheck` and search | no |

Claude Code's `LSP` tool does go to definition, find references, hover, document and workspace symbols, find implementations and call hierarchy, keyed by file, line and character, so it is most useful once a search or a read has given a location. Claude Code starts the server the first time Claude edits or queries a matching file, and doesn't start it in cloud sessions.

## Workflows

**Read** (understand before touching anything):

1. **Find the symbol:** workspace symbol search by name, instead of grep, for a type, function or component whose file you don't know.
2. **Read its type:** hover gives the resolved type, including what an inferred return or a generic resolves to.
3. **Follow it:** go to definition, into `node_modules` `.d.ts` files too; go to implementation for an interface or abstract member.
4. **Measure the blast radius:** find references before changing anything exported. Path aliases (`@/…`), re-exports and default imports are resolved; grep misses them.
5. **Trace callers** with the call hierarchy when the question is "who calls this, with what".

**Edit** (iterate until the checker is clean):

1. Read first, then find references for every definition you will change.
2. Make every planned edit, including each reference site, before checking.
3. Read the diagnostics: pushed after the edit (Claude Code with TypeScript 6, OpenCode, oh-my-pi), the `diagnostics` action (oh-my-pi), or `yarn typecheck` (always with TypeScript 7 in Claude Code).
4. Fix what the change broke; ignore hints unrelated to the task. Review a quick fix's edit before applying it.
5. Run the related tests, then the full `yarn typecheck`, lint and tests before calling it done (decision 5).

## Gotchas

- **One tsconfig project at a time.** The server answers within the tsconfig project that owns the file. A file no tsconfig includes gets a default "inferred" project with the wrong settings, and references stop at a project boundary unless the projects use `references`. In a monorepo, query from the app that owns the code, and search the other apps too.
- **The first request is slow.** The server loads the whole project before answering; a timeout on the first query is not an answer. Large monorepos are memory-heavy under tsserver: `maxTsServerMemory` and `tsserver.useSyntaxServer: "never"` ([references/servers.md](references/servers.md#typescript-language-server-typescript-6-and-older)).
- **tsserver plugins don't run on TypeScript 7.** The Next.js plugin (`{ "name": "next" }` in `compilerOptions.plugins`) and other language-service plugins load only into tsserver; TypeScript 7.0 has no plugin API, so their extra checks are missing from the native server's answers. `yarn build` and the lint still catch what those checks were for.
- **JavaScript files** are type-checked only with `allowJs` and `checkJs` (or `// @ts-check`); otherwise the server navigates them but reports little.
- **References are static.** Access by computed key, `any`-typed values and string-based dispatch are invisible to find-references and the call hierarchy; corroborate with search when the call site matters.
- **Stale answers after a branch switch or a big generated change:** restart the server (oh-my-pi: the `lsp` tool's `reload`; Claude Code: `/reload-plugins` or a new session) rather than trusting the old project state.

## Checklist

- [ ] The project's TypeScript major read from `<app-root>`, and the matching server named
- [ ] Wiring offered to the user, not done silently; nothing added to the repo unasked
- [ ] References found before changing an export; every site edited
- [ ] Diagnostics read after the edits, and `yarn typecheck` run (always with TypeScript 7 in Claude Code)
- [ ] Generated types regenerated, not hand-edited
- [ ] Checks that did not run named in the report
