# gemini-music-tool

Native macOS CLI and stdio MCP server for **Google Gemini Lyria Music Generation** — **Lyria 4** (`lyria-4`, default, 48 kHz lossless WAV up to 5 minutes, multi-turn editing & branching, instrumental audio references) plus legacy **Lyria 3.5** (`lyria-3.5`, image-to-music) and **Lyria 3 Clip** (`lyria-3-clip-preview`, 30s MP3 clips) on top of the Gemini Interactions API (`v1beta`) and Files API — written in **Blood `0.0.25`** on top of `blood-gemini` with zero Python runtime dependencies.

## Highlights
- **Single signed arm64 binary** replacing ~209 MB of Python 3.15 + Typer venv and tool installations.
- **100% CLI parity** with the original Python tool:
  - `music generate "prompt"` — full song via `lyria-4` (default, 48 kHz WAV, `--lyrics`, `--audio`, `--from`, `--format wav|mp3`, `--dry-run`; legacy `--model lyria-3.5` for `--image` ≤ 10)
  - `music edit ID "prompt"` — multi-turn edit or branch on a prior `lyria-4` interaction (`previous_interaction_id`, default WAV)
  - `music clip "prompt"` — legacy 30s MP3 clip via `lyria-3-clip-preview` (`$0.04`)
  - `interactions get ID` — fetch interaction status, `--out` to save audio, `--json` for full response
  - `files upload|get|list|delete` — Gemini Files API helpers for instrumental audio references
  - `pricing cost` / `pricing rates` — offline USD cost estimates and rate card
  - `completion generate <shell>` — shell completion (`bash`, `zsh`, `fish`, `powershell`, `pwsh`)
  - `guide` — 1-screen agent cheat sheet
  - `mcp` — native stdio MCP server with warm HTTP/TLS connection pooling and strict schemas
- **Sidecar provenance**: every generation writes `<stem>.prompt.txt` and (when returned) `<stem>.lyrics.txt` next to the output audio file.

## Usage
```sh
export GEMINI_API_KEY=...   # or pass --api-key

# Full 48 kHz WAV song on Lyria 4 (default):
gemini-music-tool music generate "A 2-minute warm 1970s soul ballad at 82 BPM \
with Rhodes piano, lush strings, and heartfelt vocals. End with a 20s fade-out." \
    --out soul.wav

# Inspect exact payload offline without calling the API:
gemini-music-tool music generate "A 60s synthwave track" --out synth.wav --dry-run

# Multi-turn edit (inpainting, stem swap, lyric edit, outpainting):
gemini-music-tool music edit <interaction-id> \
    "Between 0:40 and 1:00, replace the strings with a warm tenor sax solo." \
    --out soul_sax.wav

# Condition Lyria 4 on a purely instrumental audio reference:
gemini-music-tool music generate "Arrange a full bossa nova track around this \
chord progression. Instrumental only." --audio loop.wav --out bossa.wav

# Legacy image-to-music on Lyria 3.5:
gemini-music-tool music generate "Ambient track inspired by this sunset." \
    --model lyria-3.5 --image sunset.jpg --out ambient.wav

# Cost check before generating:
gemini-music-tool pricing cost --model lyria-4 --count 4
gemini-music-tool pricing rates
```

## Build & Install
```sh
make pipeline   # doctor -> lock -> check -> lint -> quality -> test -> build -> dist -> dist-verify -> security
make install    # installs signed binary to ~/.local/bin/gemini-music-tool
```
