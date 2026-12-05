# The TypeScript server in each harness

Team-written. How Claude Code, OpenCode and oh-my-pi reach the server [SKILL.md](../SKILL.md#which-server) picks. Wiring is the user's choice ([decision 2](../SKILL.md#team-decisions)): show the snippet and ask before writing it. The Claude Code setup was tested on 2026-12-05 with Claude Code 2.1.334; the OpenCode and oh-my-pi settings are from their documentation as of 2026-12. If a harness rejects the shape, check its current docs.

## Claude Code

Claude Code reaches a language server only through a plugin: the plugin's `.lsp.json` (or `lspServers` in its manifest) names the command and the file extensions. Plugin language servers don't start in cloud sessions.

### TypeScript 6 or older: the official plugin

1. Install the server binary ([servers.md](servers.md#typescript-language-server-typescript-6-and-older)) and check it is on the `PATH` of the shell `claude` starts from (`command -v typescript-language-server`; PowerShell: `Get-Command typescript-language-server`).
2. In a session: `/plugin install typescript-lsp@claude-plugins-official`, then `/reload-plugins` if asked.
3. Check: have Claude add a deliberate type error to a `.ts` file. A line `Found N new diagnostic issues in M files` under the edit means it works; Ctrl+O shows the errors. If nothing appears, `/plugin` → **Errors** names the problem (`Executable not found in $PATH: "typescript-language-server"`), and `claude --debug` logs `LSP server <name> failed to start: <reason>`.

The first edit after the server starts may come back without diagnostics while the project loads; the next one has them.

### TypeScript 7 or later: a local plugin

The official plugin fails to start on a TypeScript 7 workspace ([servers.md](servers.md#typescript-language-server-typescript-6-and-older)). Until an official TypeScript 7 plugin exists, a small local plugin runs the project's own native server. It lives outside the repository (for example in the user's own folder of local plugins), never in the app:

```text
typescript-native-lsp/
├── .claude-plugin/
│   └── plugin.json
└── .lsp.json
```

`.claude-plugin/plugin.json`:

```json
{
  "name": "typescript-native-lsp",
  "version": "0.1.0",
  "description": "TypeScript 7 native language server from the project's own install"
}
```

`.lsp.json`:

```json
{
  "typescript": {
    "command": "node",
    "args": ["${CLAUDE_PROJECT_DIR}/node_modules/typescript/bin/tsc", "--lsp", "--stdio"],
    "extensionToLanguage": {
      ".ts": "typescript",
      ".tsx": "typescriptreact",
      ".js": "javascript",
      ".jsx": "javascriptreact",
      ".mts": "typescript",
      ".cts": "typescript",
      ".mjs": "javascript",
      ".cjs": "javascript"
    }
  }
}
```

- When `<app-root>` isn't the project root, put it in the path: `${CLAUDE_PROJECT_DIR}/<app-root>/node_modules/typescript/bin/tsc`.
- Check it with `claude plugin validate <plugin-folder>`, try it for one session with `claude --plugin-dir <plugin-folder>`, and keep it through a marketplace the user owns.
- Disable the official plugin in that project (`/plugin disable typescript-lsp@claude-plugins-official`) so one server handles each extension.
- **No diagnostics after edits** with this server ([servers.md](servers.md#diagnostics-are-pull-only)): the `LSP` tool's navigation works; run `yarn typecheck` after edits.

## OpenCode

- **Built-in server.** OpenCode's built-in `typescript` server covers `.ts`, `.tsx`, `.js`, `.jsx`, `.mjs`, `.cjs`, `.mts` and `.cts`, and needs `typescript` among the project's dependencies. LSP is off by default; `"lsp": true` turns on every built-in server, and the agent gets their diagnostics.
- **TypeScript 7.** Disable the built-in entry and add the native server under the `lsp` key (`command` as one array, `extensions` required for a server that isn't built in; `env` and `initialization` are optional):

  ```jsonc
  {
    "$schema": "https://opencode.ai/config.json",
    "lsp": {
      "typescript": { "disabled": true },
      "typescript-native": {
        "command": ["node", "node_modules/typescript/bin/tsc", "--lsp", "--stdio"],
        "extensions": [".ts", ".tsx", ".js", ".jsx", ".mjs", ".cjs", ".mts", ".cts"]
      }
    }
  }
  ```

  If the server doesn't start, give the path to `tsc` from the project root, or as an absolute path in the user's own config rather than the repository's.
- No agent-invoked navigation tool (definition, references) is documented; navigate with search, and read the diagnostics OpenCode attaches.

## oh-my-pi

- **Built-in servers, picked for you.** oh-my-pi defines both `typescript-language-server` and `typescript-native` (`tsc --lsp --stdio`) for TypeScript and JavaScript files, and keeps one per project: `typescript-native` when the resolved `tsc` belongs to an install without `lib/tsserver.js` (TypeScript 7 or later), otherwise `typescript-language-server`. Binaries are looked up in project-local folders (`node_modules/.bin/`) before `PATH`; `lsp.localBinaries: false` uses `PATH` only. A root marker (`package.json`, `tsconfig.json` or `jsconfig.json`) must be in the folder `omp` was started from.
- **The `lsp` tool:** `diagnostics`, `definition`, `type_definition`, `implementation`, `references`, `hover`, `symbols`, `rename`, `rename_file`, `code_actions`, `status`, `reload`, `capabilities` and raw `request`, with 1-based lines. `rename` and `rename_file` apply through the server (decision 6); `status` shows which server is running; `reload` rereads the config after a binary or a branch changes. Diagnostics after a write are on by default (`lsp.diagnosticsOnWrite`), and it pulls them, so they work with the native server too.
- **Overrides** go in the project's `.omp/lsp.json`, merged by server name: only the top-level fields named change, but an object field such as `initOptions` or `settings` replaces the built-in one as a whole, so repeat the built-in keys you want to keep. For example, one tsserver process instead of two, keeping the built-in inlay-hint preferences:

  ```json
  {
    "servers": {
      "typescript-language-server": {
        "initOptions": {
          "hostInfo": "omp-coding-agent",
          "preferences": {
            "includeInlayParameterNameHints": "all",
            "includeInlayVariableTypeHints": true,
            "includeInlayFunctionParameterTypeHints": true
          },
          "tsserver": { "useSyntaxServer": "never" }
        }
      }
    }
  }
  ```
