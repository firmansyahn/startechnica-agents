# The TypeScript language servers

Team-written. What each server is, what it needs, the options worth knowing and where it falls short. Checked on 2026-12-05 against typescript 7.0.2, typescript-language-server 6.1.0 and Claude Code 2.1.334; re-check the sources at the end when a version moves.

## Contents

- typescript-language-server (TypeScript 6 and older)
- The native server (TypeScript 7 and later)
- Diagnostics are pull-only
- Projects on both majors
- Other servers
- Sources

## typescript-language-server (TypeScript 6 and older)

A community LSP server that wraps tsserver, TypeScript's own (non-LSP) editor protocol. It is what Claude Code's official `typescript-lsp` plugin and oh-my-pi's `typescript-language-server` entry run.

- **Install:** `npm install -g typescript-language-server` (a machine tool, see SKILL.md decision 4). Version 6.x needs Node 22.22.2 or later. Check with `typescript-language-server --version`.
- **Run:** `typescript-language-server --stdio`. `--log-level 4` logs everything.
- **Which TypeScript it runs:** the workspace's `node_modules/typescript` first; else `initializationOptions.tsserver.path`; else `tsserver.fallbackPath`; else the one bundled with it. Both paths take a `typescript/lib/tsserver.js` file or the `typescript/lib/` folder, not the `.bin/tsserver` shell script. The server reports which one it picked (`workspace`, `user-setting` or `bundled`).
- **On a TypeScript 7 workspace** `initialize` fails: "The TypeScript of the workspace (TypeScript 7.0.2 at …) provides no tsserver.js". Setting `tsserver.path` to a separate TypeScript 6 `lib/` makes it start, with TypeScript 6's checker; use the native server instead (SKILL.md decision 3).
- **Two processes by default:** a full tsserver and a lighter syntax server. `tsserver.useSyntaxServer: "never"` keeps one.

`initializationOptions` worth knowing:

| Option | What it does |
|---|---|
| `tsserver.path`, `tsserver.fallbackPath` | The TypeScript to run (above) |
| `tsserver.useSyntaxServer` | `"auto"` (default) or `"never"` |
| `maxTsServerMemory` | tsserver's old-space limit in MB, for very large projects |
| `tsserver.logVerbosity`, `tsserver.logDirectory` | tsserver's own log files (`off` by default; logs go to `.log/` in the workspace unless a folder is given) |
| `plugins` | Extra tsserver plugins as `{ name, location }`; plugins named in the tsconfig load anyway |
| `preferences` | tsserver preferences: import style, inlay hints, quote style |
| `disableAutomaticTypingAcquisition` | Stop fetching `@types` packages for untyped modules |

## The native server (TypeScript 7 and later)

TypeScript 7 is the native (Go) port of the compiler; `typescript@latest` is 7.x since July 2026. It ships its language server in the same binary: `tsc --lsp --stdio` speaks LSP directly, with no tsserver and no wrapper. `--lsp` is not in `tsc --help`.

- **Run it from the project's install**, so the server and `yarn tsc` are the same build: `node <app-root>/node_modules/typescript/bin/tsc --lsp --stdio`. Launch it with `node` and the file path rather than through a package manager, whose own output on stdout would corrupt the protocol. The package pulls a per-platform binary as an optional dependency, so a `node_modules` installed on another OS won't run it.
- **It answers as `typescript-go`** in `serverInfo`, and offers hover, definition, type definition, implementation, references, document and workspace symbols, call hierarchy, rename, code actions, formatting, completion, signature help, inlay hints, semantic tokens and pull diagnostics.
- **No plugin API in 7.0.** Language-service plugins (the Next.js `next` plugin, styled-components and the like) don't load. TypeScript 7.1 is expected to bring a new, different API.
- **Behaviour changes from 6.0** surface as diagnostics: options deprecated in 6.0 (`target: es5`, `baseUrl`) are errors, and JavaScript checking was reworked (JSDoc `@enum` is no longer special, postfix `!` in JS is not supported).

## Diagnostics are pull-only

The native server reports a file's errors only when the client asks (`textDocument/diagnostic`). It never pushes them (`textDocument/publishDiagnostics`) for source files, whether or not the client says it can pull. Clients differ:

- **Claude Code** (2.1.334): navigation through the `LSP` tool works, but no "Found N new diagnostic issues" line follows an edit. The same edit under `typescript-language-server` with TypeScript 6 shows the error. Run `yarn typecheck` after edits.
- **oh-my-pi** sends pull requests, so its diagnostics after a write and its `diagnostics` action work with the native server.

If a harness gains pull support, the gap closes; re-test with a deliberate type error before relying on it.

## Projects on both majors

TypeScript 7.0 can sit beside 6.0 for tools that still need the old API (typescript-eslint, embedded-language tooling):

```json
{
  "devDependencies": {
    "@typescript/native": "npm:typescript@^7.0.2",
    "typescript": "npm:@typescript/typescript6@^6.0.2"
  }
}
```

There `yarn tsc` runs 7.0 and `tsc6` runs 6.0. The compatibility package re-exports the 6.0 API but has no `lib/tsserver.js`, so `typescript-language-server` can't run on it: use the native server from the 7.x package's `bin/tsc`.

## Other servers

- **vtsls** (`@vtsls/language-server`, `vtsls --stdio`): another tsserver wrapper, built on VS Code's TypeScript extension. Same limit: it runs tsserver, so not the TypeScript 7 checker.
- **deno lsp** for Deno projects (`deno.json`); the Node servers above misread Deno's imports.
- **Linters as servers** (`vscode-eslint-language-server`, `biome lsp-proxy`) add lint diagnostics beside the type checker, not instead of it; the project's `yarn lint` stays the gate.

## Sources

- TypeScript 7.0 announcement: <https://devblogs.microsoft.com/typescript/announcing-typescript-7-0/>
- typescript-language-server: <https://github.com/typescript-language-server/typescript-language-server> (`docs/configuration.md`, `CHANGELOG.md`)
- Claude Code: <https://code.claude.com/docs/en/plugins/code-intelligence.md>, the `lspServers` fields in <https://code.claude.com/docs/en/plugins-reference>
- The official plugin, and the request for a TypeScript 7 one: <https://github.com/anthropics/claude-plugins-official/tree/main/plugins/typescript-lsp>, <https://github.com/anthropics/claude-plugins-official/issues/4492>
- oh-my-pi: `docs/lsp-config.md` and `docs/tools/lsp.md` in <https://github.com/can1357/oh-my-pi>
- OpenCode: <https://opencode.ai/docs/lsp/>
