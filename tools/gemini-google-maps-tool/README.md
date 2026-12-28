# gemini-google-maps-tool

Native Blood 0.0.25 CLI and stdio MCP server for **Google Gemini Google Maps Grounding**, built on the shared [`blood-gemini`](../blood-gemini) SDK.

## Features

- **100% Native macOS arm64 Binary** — zero Python runtime, sub-millisecond startup, ad-hoc codesigned, zero Homebrew dylib dependencies.
- **Full CLI Parity** — `query`, `completion` (`bash`/`zsh`/`fish`), `list-models`, `guide`, and `mcp`.
- **Google Maps Grounding** — `googleMaps` tool with optional `--lat-lon LAT,LON` (`toolConfig.retrievalConfig.latLng`), `--enable-widget` (`googleMapsWidgetContextToken`), place citations (`grounding_chunks`, `grounding_supports`), progressive `-v`/`-vv`/`-vvv` stderr logging, JSON (default) or Markdown (`--text` / `-t`) output, `--stdin`, and offline `--dry-run`.
- **Native Stdio MCP Server** — `gemini-google-maps-tool mcp` exposes `maps_query`, `maps_parse_lat_lon`, and `maps_list_models` over a warm pooled HTTP/TLS connection with strict `@std.Json(deny_unknown_fields)` schemas.
- **Least-Privilege Architecture** — `pkg/core` runs with `caps: []` (pure, zero I/O, zero `unsafe`).

## Quick Start

```bash
export GEMINI_API_KEY="your-api-key"

# Basic query (JSON output)
gemini-google-maps-tool query "Best coffee shops in Amsterdam"

# Location-grounded query with full grounding metadata (-v)
gemini-google-maps-tool query "Italian restaurants nearby" \
  --lat-lon "52.37,4.89" -v

# Markdown output with numbered Google Maps Sources
gemini-google-maps-tool query "Best museums in Paris" --text

# Offline dry-run (inspect generateContent JSON payload)
gemini-google-maps-tool query "Sushi nearby" --lat-lon "37.78193,-122.40476" --enable-widget --dry-run

# Shell completion
eval "$(gemini-google-maps-tool completion zsh)"

# Agent cheat sheet & MCP server
gemini-google-maps-tool guide
gemini-google-maps-tool mcp
```

## Development & Verification

```bash
make pipeline   # doctor -> lock -> check -> lint -> quality (bandage) -> test -> build -> dist -> dist-verify -> security
make install    # install signed binary to ~/.local/bin/gemini-google-maps-tool
```
