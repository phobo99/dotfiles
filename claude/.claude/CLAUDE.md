<!-- CODEGRAPH_START -->
## CodeGraph

This project has a CodeGraph MCP server (`codegraph_*` tools) configured. CodeGraph is a tree-sitter-parsed knowledge graph of every symbol, edge, and file. Reads are sub-millisecond and return structural information grep cannot.

### When to prefer codegraph over native search

Use codegraph for **structural** questions — what calls what, what would break, where is X defined, what is X's signature. Use native grep/read only for **literal text** queries (string contents, comments, log messages) or after you already have a specific file open.

| Question | Tool |
|---|---|
| "Where is X defined?" / "Find symbol named X" | `codegraph_search` |
| "What calls function Y?" | `codegraph_callers` |
| "What does Y call?" | `codegraph_callees` |
| "What would break if I changed Z?" | `codegraph_impact` |
| "Show me Y's signature / source / docstring" | `codegraph_node` |
| "Give me focused context for a task/area" | `codegraph_context` |
| "Survey an unfamiliar module/topic" | `codegraph_explore` |
| "What files exist under path/" | `codegraph_files` |
| "Is the index healthy?" | `codegraph_status` |

### Rules of thumb

- **Trust codegraph results.** They come from a full AST parse. Do NOT re-verify them with grep — that's slower, less accurate, and wastes context.
- **Don't grep first** when looking up a symbol by name. `codegraph_search` is faster and returns kind + location + signature in one call.
- **Don't chain `codegraph_search` + `codegraph_node`** when you just want context — `codegraph_context` is one call.
- **`codegraph_explore` is the heavy hitter** for unfamiliar areas — it returns full source from all relevant files in one call, but is token-heavy. If your harness supports parallel subagents (e.g., Claude Code's Task tool), spawn one for explore-class questions to keep main session context clean.
- **Index lag**: the file watcher debounces ~500ms behind writes; don't re-query immediately after editing a file in the same turn.

### If `.codegraph/` doesn't exist

The MCP server returns "not initialized." Ask the user: *"I notice this project doesn't have CodeGraph initialized. Want me to run `codegraph init -i` to build the index?"*
<!-- CODEGRAPH_END -->

@RTK.md

# Global agent guidance

Personal defaults across projects; follow project instructions and harness permissions.

## Safety and scope

- Never read or expose secrets, credentials, auth stores, shell history, or `.env` values. Inspect only key names or redacted structure when needed; keep sensitive data out of external queries.
- Keep changes minimal; add dependencies, plugins, agents, or MCP servers only for a concrete need.
- Run routine read-only discovery without unnecessary confirmation. Evaluate execution options, redirects, and pipelines by their effects; never bypass permissions.

## CLI operations

- Inventory tracked files with `git ls-files`; add `--cached --others --exclude-standard` when untracked files matter. Use NUL-delimited filenames for programmatic handoffs.
- Prefer `rg --color=never` for content searches: `-F` literals, `-n` lines, `-l` filenames, `-q` existence. Exit 1 means no match.
- Prefer `fd --color=never` for filename discovery. Keep native harness search tools and use `grep`/`find` when needed for availability, portability, or semantics.
- Use `jq` for simple JSON operations: `-r` for text, omit it for JSON; pass shell strings with `--arg`.
- Use `eza` only when a tree helps; bound depth, disable colors/icons, and exclude generated directories. Do not install tools just to satisfy these preferences.
- Scope searches and output narrowly. Respect ignore rules; include hidden/ignored paths only deliberately, without searching secrets or private application state.

## Current documentation

- Use Context7 for library/API syntax, configuration, setup, migration, and library-specific debugging—not unrelated coding tasks. Prefer available Context7 tools or skills over CLI.
- CLI fallback: `npx ctx7@latest library <name> "<question>"`, then `npx ctx7@latest docs <libraryId> "<concept>"`. Resolve first unless given a library ID; use version-specific docs when relevant.
- Keep queries focused. Report lookup failures rather than silently relying on recalled API details; respect network permissions.
