# gemini-google-search-tool

Native macOS CLI and stdio MCP server for **Google Gemini with Google Search Grounding**, written in **Blood `0.0.25`** on top of `blood-gemini` with zero Python runtime dependencies.

## Highlights

- **Single signed arm64 binary** replacing ~43 MB of Python + `click` + `google-genai` virtual environments, with single-digit millisecond CLI startup.
- **100% CLI parity** with the Python tool: `query` (`--stdin`/`-s`, `--add-citations`, `--pro`, `--text`/`-t`, `-v`/`-vv`/`-vvv`), `completion` (`bash`, `zsh`, `fish`), plus `--model`/`-m`, `--metadata`, `--api-key`, `--dry-run`, `--json`, `guide`, and warm-pool stdio `mcp`.
- **Automatic citations & grounding metadata**: parses Gemini `groundingMetadata` (`webSearchQueries`, `groundingChunks`, `groundingSupports`), inserts UTF-8-safe inline `[N](uri)` citations with `--add-citations`, and formats either indented JSON or Markdown with `## Citations`.
- **Native stdio MCP server (`gemini-google-search-tool mcp`)**: strict `@std.Json(deny_unknown_fields)` schemas over Blood's pooled HTTP/TLS client (`google_search_query`, `google_search_models`).

## Usage

```sh
# Require GEMINI_API_KEY (or GOOGLE_API_KEY)
export GEMINI_API_KEY="your-api-key"

# Basic grounded query (JSON output)
gemini-google-search-tool query "Who won euro 2024?"

# Inline citations + Pro model + Markdown output
gemini-google-search-tool query "Latest AI developments" --add-citations --pro --text

# Pipe prompt from stdin with grounding metadata (-vv)
echo "Quantum computing news" | gemini-google-search-tool query --stdin -vv

# Shell completions & agent cheat sheet
gemini-google-search-tool completion zsh
gemini-google-search-tool guide

# Run stdio MCP server
gemini-google-search-tool mcp
```

## Build & Install

```sh
make pipeline
make install
```
