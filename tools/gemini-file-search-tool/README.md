# gemini-file-search-tool

Native **Blood 0.0.25** CLI and stdio **MCP server** for Google's fully managed RAG system (**Gemini File Search API**), built on the shared [`blood-gemini`](https://github.com/dnvriend/blood-gemini) SDK.

## Features

- **Single self-contained native macOS binary** — zero Python/Node runtime, zero Homebrew dylibs, millisecond cold startup.
- **Full CLI parity** with the Python tool:
  - Store CRUD: `create-store`, `list-stores`, `get-store`, `update-store`, `delete-store` (plus `store create|list|get|update|delete`)
  - Document management: `list-documents`, `delete-document` (plus `docs list|delete`)
  - Concurrent resumable uploads: `upload <paths/globs...> --store <store>` over Blood's pooled HTTP/TLS client with local mtime + SHA-256 caching (`~/.config/gemini-file-search-tool/stores/`), `.gitignore` filtering, 0-byte / 50 MB / base64-image validation, `--max-tokens` / `--max-overlap` chunking config, custom metadata (`--title`, `--url`, `--file-name`), `--dry-run`, `--rebuild-cache`, and `--no-wait` async mode
  - Natural language RAG querying: `query <prompt> --store <store>` with model aliases (`flash`, `pro`, `3-flash`, `3-pro`, `3.8-flash`), `--metadata-filter`, `--thinking-level`, `--query-grounding-metadata` citations, `--show-cost` USD breakdown, and optional `--enhance-mode generic|code-rag|obsidian` (+ `--dry-run-enhancement`)
  - Local cache tooling: `sync-cache`, `cache-report`, `flush-cache`
  - Agent-first discovery: `guide` (1-screen cheat sheet), global `--json` structured errors
- **Native stdio MCP server (`gemini-file-search-tool mcp`)** with strict `@std.Json(deny_unknown_fields)` schemas over a warm HTTP/TLS connection pool (`store_list`, `store_create`, `store_get`, `store_delete`, `document_list`, `document_delete`, `upload_files`, `query_store`, `cache_report`, `sync_cache`).

## Authentication

Set `GOOGLE_API_KEY` (preferred) or `GEMINI_API_KEY`, or pass `--api-key KEY`:

```sh
export GEMINI_API_KEY="AIza..."
```

## Quick Start

```sh
# List stores
gemini-file-search-tool list-stores

# Create a store
gemini-file-search-tool create-store "my-codebase"

# Preview files matching a glob (respects .gitignore)
gemini-file-search-tool upload "src/**/*.py" --store "my-codebase" --dry-run -v

# Upload with custom chunking and metadata
gemini-file-search-tool upload "docs/**/*.md" --store "my-codebase" \
  --title "Docs" --max-tokens 300 --max-overlap 25 --num-workers 8 -v

# Query with citations and cost tracking
gemini-file-search-tool query "How does authentication work?" \
  --store "my-codebase" --query-grounding-metadata --show-cost -v

# Async upload + parallel sync
gemini-file-search-tool upload "*.pdf" --store "my-codebase" --no-wait
gemini-file-search-tool sync-cache --store "my-codebase" --num-workers 8
gemini-file-search-tool cache-report --store "my-codebase" --all
```

## MCP Server

Configure in `.mcp.json` or Claude Desktop / Cursor:

```json
{
  "mcpServers": {
    "gemini-file-search-tool": {
      "command": "gemini-file-search-tool",
      "args": ["mcp"]
    }
  }
}
```

## Architecture

- `pkg/core` (`caps: []`, zero I/O, zero `unsafe`): pure File Search payload builders, REST response parsers, model alias & pricing engine, glob/gitignore matcher, file byte validation, and local cache JSON serialization.
- `apps/cli`: least-privilege CLI, concurrent resumable upload & operation polling over `blood-gemini` + Blood `http.Client`, filesystem/cache I/O, native stdio MCP server, and offline `http.Client.Stub` tests.

## Development & Release Pipeline

```sh
make pipeline   # doctor -> lock -> check -> lint --dead -> bandage -> test --guard -> build -> dist -> dist-verify -> security
make install    # installs signed binary to ~/.local/bin/gemini-file-search-tool
```
