# gemini-url-context-tool

Native Blood 0.0.25 CLI and stdio MCP server for querying Google's Gemini models with the **URL Context** tool (and optional **Google Search** grounding), built on `blood-gemini`.

## Features

- **Native macOS arm64 binary**: self-contained, ad-hoc signed, zero Python runtime or Homebrew dylibs.
- **100% CLI parity** with the Python `gemini-url-context-tool`: `query [PROMPT]`, `--stdin` / `-s`, `--no-search-tool`, `--verbose` / `-v`, `--text` / `-t`, `--version`.
- **Agent-first ergonomics**: `--model` / `-m`, `--api-key`, `--json`, `--format`, `--dry-run`, `guide`, and native stdio `mcp` server (`url_context_query`, `url_context_dry_run`) over a warm HTTP/TLS pool.
- **Least-privilege architecture**: pure `pkg/core` (`caps: []`, zero I/O, zero `unsafe`) + thin `apps/cli`.

## Build & Install

```sh
make pipeline
make install
```

## Configuration

Set `GEMINI_API_KEY` (or `GOOGLE_API_KEY` fallback, or pass `--api-key`):

```sh
export GEMINI_API_KEY='your-api-key'
```

## CLI Usage

```sh
# Basic query (JSON output with url_context_metadata)
gemini-url-context-tool query "Summarize https://example.com"

# Read prompt from stdin
echo "Analyze https://example.com" | gemini-url-context-tool query --stdin

# Disable Google Search (URL context only)
gemini-url-context-tool query "Extract details from https://example.com" --no-search-tool

# Verbose JSON with grounding_metadata and [INFO] logs on stderr
gemini-url-context-tool query "Summarize https://example.com" --verbose

# Plain text output
gemini-url-context-tool query "Summarize https://example.com" --text

# Preview generateContent JSON payload offline
gemini-url-context-tool query "Summarize https://example.com" --dry-run

# 1-screen agent cheat sheet
gemini-url-context-tool guide
```

## MCP Server

Add to your MCP client config (see `.mcp.json`):

```json
{
  "mcpServers": {
    "gemini-url-context-tool": {
      "command": "gemini-url-context-tool",
      "args": ["mcp"]
    }
  }
}
```

Tools exposed:
- `url_context_query` — Query Gemini with URL Context (and optional Google Search grounding).
- `url_context_dry_run` — Validate a prompt and preview the Gemini `generateContent` JSON request payload.
