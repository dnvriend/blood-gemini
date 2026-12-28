# gemini-ocr-tool

Native macOS CLI and stdio MCP server for **Google Gemini OCR** on images (`.png`, `.jpg`, `.jpeg`, `.webp`, `.heic`, `.heif`) and PDFs (`.pdf`), written in **Blood `0.0.25`** on top of `blood-gemini` with zero Python, Pillow, `google-genai`, or `tqdm` dependencies.

## Highlights
- **Single signed arm64 binary** replacing ~187 MB of Python 3.15 + `google-genai` + `pillow` + `click` + `tqdm` venvs.
- **Gemini `v1alpha` API** with optional part-level `mediaResolution` (`low`, `medium`, `high`, `ultra-high`) and configurable `thinkingLevel` (`low` default).
- **100% CLI parity** with the Python tool: `gemini-ocr-tool "*.png" output.md`, natural filename sort (`IMG_2` before `IMG_10`), parallel batch execution over Blood's pooled HTTP/TLS reactor, `<!-- Source: ... -->` Markdown assembly, partial failure reporting, token/cost breakdown, and shell completions (`bash`, `zsh`, `fish`).
- **Native image downscaling (zero Pillow)**: optional `--max-dim <px> --jpeg-quality <1-100>` powered by `gemini_core.prepare_image_jpeg`.
- **Agent-first CLI & native stdio MCP server**: `extract`, `discover`, `models`, `presets`, `guide`, `--dry-run`, `--json`, and warm-pool `gemini-ocr-tool mcp`.

## Quick Start

```sh
export GEMINI_API_KEY=your_api_key

# Batch OCR matching files in natural sort order
gemini-ocr-tool "*.png" output.md
gemini-ocr-tool "docs/**/*.pdf" chapter.md --max-workers=8 --media-resolution=high

# Single-file OCR to stdout or JSON
gemini-ocr-tool extract invoice.png --preset tables --json

# Offline glob preview & agent guide
gemini-ocr-tool discover "scans/*.png" --json
gemini-ocr-tool guide
```

## Build & Install

```sh
make pipeline
make install
```
