# AGENTS.md — blood-gemini

Native **Blood `0.0.25`** monorepo containing the shared Google Gemini REST SDK (`pkg/core`, `pkg/client`) and 11 standalone CLI + stdio MCP tools under `tools/`.

## Architecture

- `pkg/core` (`gemini_core`, `caps: []`) — pure domain helpers, zero I/O, zero `unsafe`: error taxonomy, JSON/fixed-point formatting, MIME tables, SIMD base64, native Lanczos image resize (`image`), WAV codec, and 127-tap Kaiser β=10.5 24→48 kHz VHQ upsampler.
- `pkg/client` (`gemini_client`) — pooled `http.Client` wrapper (`v1beta` & `v1alpha`), API key resolution, transient retry (`429`/`503`/`504`), concurrent batching (`execute_all`), Files API resumable uploads, `generateContent`, `decisions`, and `interactions`.
- `tools/<tool>/{pkg/core,apps/cli}` — each tool keeps its own pure `pkg/core` (`caps: []`) and least-privilege `apps/cli` binary + stdio MCP server.

## Verification

Always run `make pipeline` before committing (`doctor → lock → check → lint --dead → quality (bandage) → test --guard → build → dist → dist-verify → security`).

## Hard Rules

- Zero `unsafe` outside `ffi/` (enforced by `make security`).
- Never pass a manual `Content-Length` header alongside `http.ClientRequest.with_bytes_body` (Blood emits `Content-Length` automatically).
- Never commit secrets, personal paths, or build outputs (`dist/`, `.blood/`).
