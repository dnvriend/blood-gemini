# gemini-transcribe-tool

Native Blood `0.0.25` CLI and stdio MCP server for the **Gemini 3.5 Transcribe API** (`gemini-3.5-transcribe` over Google's Interactions + Files APIs), built on the shared [`blood-gemini`](../blood-gemini) SDK.

Provides speaker diarization, word-level timestamps, verbatim/smart modes, custom vocabulary biasing (up to 1,000 terms), automatic overlapping chunking via `ffmpeg`/`ffprobe`, text/JSON/SRT/WebVTT/Markdown rendering, and per-run cost reporting.

## Quick Start

```bash
export GEMINI_API_KEY=...   # or GOOGLE_API_KEY

# Plain text with speaker labels (diarization on by default)
gemini-transcribe-tool transcribe audio.m4a

# Dutch audio, SRT subtitles, written to file
gemini-transcribe-tool transcribe -l nl-NL -f srt -o podcast.srt podcast.m4a

# Verbatim + word timestamps as JSON
gemini-transcribe-tool transcribe --timestamps -f json meeting.m4a

# WebVTT or Markdown output
gemini-transcribe-tool transcribe --timestamps -f vtt meeting.m4a
gemini-transcribe-tool transcribe --timestamps -f markdown meeting.m4a

# Smart mode: cleaned-up reading copy (requires --no-diarization)
gemini-transcribe-tool transcribe --mode smart --no-diarization lecture.m4a

# Bias recognition toward domain terms
gemini-transcribe-tool transcribe -V Kubernetes -V BigQuery ops.m4a

# Preview chunk plan and estimated cost without calling the API
gemini-transcribe-tool transcribe --dry-run long-show.m4a
gemini-transcribe-tool transcribe --dry-run --json long-show.m4a

# 1-screen agent cheat sheet & language list
gemini-transcribe-tool guide
gemini-transcribe-tool list-languages --json
```

## Commands

| Command | Description |
|---------|-------------|
| `transcribe AUDIO` | Transcribe an audio/video file (`m4a`, `mp3`, `wav`, `flac`, `ogg`, `opus`, `aac`, `webm`, `mp4`, `mov`, `mkv`) |
| `completion generate <shell>` | Generate shell completion script (`bash`, `zsh`, `fish`, `powershell`, `pwsh`) |
| `list-languages` | List all 82 supported BCP-47 language codes (`--json` supported) |
| `guide` | Print 1-screen agent cheat sheet |
| `mcp` | Run native stdio MCP server over a warm HTTP/TLS pool |

## Options (`transcribe`)

| Option | Default | Description |
|--------|---------|-------------|
| `-l, --language` | auto-detect | BCP-47 hint, repeatable (82 locales, e.g. `-l nl-NL`) |
| `-V, --vocabulary` | — | Custom vocabulary term, repeatable (max 1000) |
| `-m, --mode` | `verbatim` | `verbatim` (keeps fillers) or `smart` (cleaned up) |
| `--diarization` / `--no-diarization` | on | Speaker labels (verbatim only) |
| `--timestamps` / `--no-timestamps` | off | Word start/end offsets (verbatim only) |
| `-f, --format` | `text` | `text`, `json`, `srt`, `vtt`, or `markdown` (`md`) |
| `--json` | off | JSON output and structured JSON errors |
| `-o, --output` | stdout | Write transcript to file |
| `--model` | `gemini-3.5-transcribe` | Transcribe model id |
| `--max-chunk-minutes` | `58` / `28` | Override max chunk length (API cap: 60 / 30 min with features) |
| `--overlap-seconds` | `30.0` | Overlap between consecutive chunks |
| `--dry-run` | off | Probe duration and report chunk plan + estimated cost only |
| `--api-key` | env | Override `GEMINI_API_KEY` / `GOOGLE_API_KEY` |

## MCP Server

Run `gemini-transcribe-tool mcp` (configured in `.mcp.json`) for a persistent stdio MCP server sharing a warm HTTP/TLS connection pool:

- `transcribe_audio` — transcribe audio/video with full option support (write to `output` path for large transcripts to keep context compact)
- `transcribe_dry_run` — probe duration, chunk plan, and estimated cost offline
- `list_languages` — list all 82 supported BCP-47 language codes

## Build & Verify

```bash
make pipeline   # doctor -> lock -> check -> lint -> quality -> test -> build -> dist -> dist-verify -> security
make install    # install signed arm64 binary to ~/.local/bin/gemini-transcribe-tool
```

## License

MIT · Dennis Vriend
