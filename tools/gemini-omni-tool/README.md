# gemini-omni-tool

Native Blood `0.0.25` CLI and stdio MCP server for **Google Gemini Omni** video generation, editing, extension, Files API uploads, and offline cost estimation — built on the shared [`blood-gemini`](../blood-gemini) SDK.

## Features

- **100% CLI parity** with the Python `gemini-omni-tool` (`video generate|edit|extend`, `interactions get`, `files upload|get`, `pricing cost|rates`, `completion generate`)
- **Zero runtime dependencies**: self-contained signed macOS arm64 binary (< 3 MB, instant cold start, zero Python/uv `.venv` overhead)
- **Agent-first ergonomics**: `--dry-run` exact payload preview, `--json` structured output and errors, `guide` 1-screen cheat sheet, and deterministic exit codes (`0` ok, `1` API/domain error, `2` CLI usage error)
- **Native stdio MCP server (`gemini-omni-tool mcp`)**: 8 strict-schema tools over a warm HTTP/TLS connection pool

## Install

```bash
make pipeline   # doctor -> lock -> check -> lint -> quality -> test -> build -> dist -> dist-verify -> security
make install    # installs signed binary to ~/.local/bin/gemini-omni-tool
```

Authenticate with a [Gemini API key](https://aistudio.google.com/):

```bash
export GEMINI_API_KEY=...   # or pass --api-key on each command
gemini-omni-tool --version
gemini-omni-tool guide
```

## Commands

| Command | Description |
|---------|-------------|
| `video generate "prompt"` | Text/image/video → video (`--aspect`, `--resolution`, `--image`, `--video`, `--task`, `--out`, `--dry-run`, `--json`) |
| `video edit "instruction"` | Edit a generated video (`--previous ID`) or an uploaded file (`--video FILE`) |
| `video extend "prompt"` | Append a 3–10s continuation (40s total cap) via `--previous` or `--video` |
| `interactions get ID` | Interaction status; `--json` for full response, `--out` to save the video |
| `files upload PATH` | Upload via resumable Files API and poll until `ACTIVE` (`--wait`/`--no-wait`) |
| `files get ID` | File processing state (`--json` for full descriptor) |
| `pricing cost` | Offline USD cost estimate (`--seconds`, `--resolution`, `--images`, `--audio-seconds`, `--video-seconds`, `--json`) |
| `pricing rates` | Offline token rate card (`--json` supported) |
| `completion generate <shell>` | Shell completion (`bash`, `zsh`, `fish`, `powershell`, `pwsh`) |
| `guide` | 1-screen agent cheat sheet |
| `mcp` | Run native stdio MCP server with warm HTTP/TLS pool |

## Examples

```bash
# Check cost offline first (free):
gemini-omni-tool pricing cost --seconds 10 --resolution 360p

# Preview exact API payload offline (free):
gemini-omni-tool video generate "A marble rolling on a chain reaction track" \
    --aspect 9:16 --resolution 360p --dry-run

# Draft at 360p, then finalize at 4K (automatic uri delivery + polling):
gemini-omni-tool video generate "A marble rolling on a chain reaction track" \
    --aspect 9:16 --resolution 360p --out draft.mp4
gemini-omni-tool video generate "A marble rolling on a chain reaction track" \
    --resolution 4k --out final.mp4

# Stateful edit & extension (works in all regions including EEA/CH/UK):
gemini-omni-tool video edit "Make the violin invisible. Keep everything else the same." \
    --previous v1_abc123 --out edited.mp4
gemini-omni-tool video extend "Camera pans up over the mountains" \
    --previous v1_abc123 --out extended.mp4
```

## MCP Server

Add to `.mcp.json`:

```json
{
  "mcpServers": {
    "gemini-omni-tool": {
      "command": "gemini-omni-tool",
      "args": ["mcp"]
    }
  }
}
```

Exposed tools: `omni_video_generate`, `omni_video_edit`, `omni_video_extend`, `omni_interactions_get`, `omni_files_upload`, `omni_files_get`, `omni_pricing_cost`, `omni_pricing_rates`.

## Architecture

- `pkg/core` (`caps: []`, zero I/O, zero `unsafe`): pure payload builders, REST step extractors, pricing math, MIME rules, shell completion scripts, and unit tests.
- `apps/cli`: thin CLI + Files polling/URI download helpers + native stdio MCP server + offline `http.Client.Stub` integration tests.

## License

MIT · Dennis Vriend
