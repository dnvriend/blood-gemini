# blood-gemini

Shared native **Blood `0.0.25`** SDK and **11-CLI + stdio MCP server suite** for Google Gemini REST APIs (`v1beta` and `v1alpha`).

Zero Python virtual environments, zero external runtime dependencies, zero Homebrew dylibs — all 11 signed macOS arm64 binaries together take ~27.5 MB and start in 3–5 ms.

## Workspace Layout

```text
blood-gemini/
├── pkg/
│   ├── core/          # gemini_core (caps: [], pure MIME/base64/image resize/WAV + 127-tap Kaiser 24->48 kHz VHQ)
│   └── client/        # gemini_client (pooled http.Client, retries, Files API, generateContent, interactions, decisions)
└── tools/
    ├── gemini-decision-tool/        # Gemini Decisions API v2.0 (noul/choice/score/gate/batch + Claude hooks)
    ├── gemini-tts-tool/             # Gemini TTS (30 voices, profiles.yaml, 48 kHz uncompressed PCM WAV)
    ├── gemini-ocr-tool/             # v1alpha high-res OCR (images & PDFs, native image resize)
    ├── gemini-url-context-tool/     # URL Context + optional Google Search grounding
    ├── gemini-google-search-tool/   # Google Search grounding + inline citations
    ├── gemini-google-maps-tool/     # Google Maps grounding (--lat-lon, place citations, widget tokens)
    ├── gemini-music-tool/           # Lyria music generation/editing/clips (Interactions + Files API)
    ├── gemini-transcribe-tool/      # Audio/video transcription (82 locales, diarization, SRT/VTT/JSON/MD)
    ├── gemini-omni-tool/            # Video generation/editing/extension (Interactions + Files API)
    ├── gemini-nano-banana-tool/     # Image generation/editing/chat/batch (native Blood image codec)
    └── gemini-file-search-tool/     # Managed File Search RAG stores, concurrent uploads & SHA-256 cache
```

Every CLI ships with:
- `--version`, `--help`, `--json`, `--dry-run`, and a 1-screen `guide` agent cheat sheet.
- A native stdio MCP server (`<tool> mcp`) sharing a warm HTTP/TLS 1.3 connection pool across tool calls.

## Prerequisites

- **Blood `0.0.25`** (`blood`, `bandage`), `clang`, `codesign` (macOS)
- `GEMINI_API_KEY` (or `GOOGLE_API_KEY`) environment variable

## Quick Start

```sh
# Check, lint, audit, test, build, sign, verify, and security-scan all 11 tools:
make pipeline

# Install all 11 signed binaries into ~/.local/bin/:
make install
```

## Authentication

```sh
export GEMINI_API_KEY="your-api-key"
```
