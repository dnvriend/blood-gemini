# gemini-decision-tool

Native macOS CLI and stdio MCP server for the **Gemini Decisions API v2.0** (`POST https://generativelanguage.googleapis.com/v1beta/decisions`, default model `gemini-decision-2`, with `gemini-decision-1` also supported), written in **Blood `0.0.25`** with zero runtime dependencies.

Evaluates calibrated yes/no (`noul`), multiple-choice (`choice`), and rubric-scoring (`score`) questions over text, stdin, images, audio, video, and PDFs in a single prefill pass with `$0` output tokens (`$0.10 / 1M` input tokens).

## Highlights vs. Python `uv` CLI

- **Single signed arm64 binary (~3.3 MB)** instead of a 17 MB / 1,052-file Python 3.15 venv.
- **22–32× faster offline commands** (~3.2 ms vs. ~95–102 ms for `--version`, `policy list`, `pricing`, `--dry-run`).
- **3.6× faster concurrent batches** via Blood's pooled `http.Client.Reactor` + `execute_all` (zero per-request TLS reconnects, SIMD CSV/base64).
- **Warm stdio MCP server (`gemini-decision-tool mcp`)** keeping TLS connections warm across tool calls (~98 ms/decision vs. ~245 ms per CLI invocation).
- **Native image resizing (`--max-dim 1024 --jpeg-quality 84 --bg #554b42`)** using Blood's first-party `image` package (Lanczos downscale + RGBA background flattening + baseline JPEG 4:2:0) with zero Pillow dependency.

## Setup

```sh
export GEMINI_API_KEY="your-api-key"
make pipeline   # doctor -> lock -> check -> lint -> bandage -> test -> build -> dist -> dist-verify -> security
make install    # installs signed binary to ~/.local/bin/gemini-decision-tool
```

## Exit-Code Contract (CI/CD, Terraform, Ansible, & Agent Hooks)

- `0` — **PASS** / allow
- `2` — **FAIL** / block
- `3` — **ESCALATE** (low confidence or `on_fail: "escalate"`)
- `1` — **ERROR** (API/network/validation error — fail-closed)

## Usage

```sh
# 1. Pipe stdin into a yes/no gate or capture raw value with -q:
echo "aws s3 ls" | gemini-decision-tool decide noul "Is this command read-only?" \
  --threshold 0.9 --min-confidence 0.8
PROB=$(gemini-decision-tool decide noul "Did the item arrive damaged?" \
  --input "The blue mug arrived cracked." -q)

# 2. Policy gates (built-in packs: shell-readonly, terraform-plan, git-diff,
#    blender-ref-compare, narration-qa, video-flicker-qa):
gemini-decision-tool policy list
gemini-decision-tool decide gate shell-readonly --input "aws s3 ls s3://my-bucket"
gemini-decision-tool decide gate shell-readonly --input "rm -rf /tmp/foo" --hook-format claude

# 3. Labeled multimodal visual QA with native Lanczos resize + RGBA flatten:
gemini-decision-tool decide gate blender-ref-compare \
  --image "Reference=ref.png" --image "Candidate=render.png" \
  --max-dim 1024 --jpeg-quality 84 --bg "#554b42" --resolution high

# 4. Concurrent batch scanning (globs, PDFs, Qualys CSVs, JSONL):
gemini-decision-tool decide batch contract_policy.json "contracts/*.pdf" \
  --resolution low --concurrency 16 --only-flagged
gemini-decision-tool decide batch qualys_policy.json --csv findings.csv \
  --id-column QID --concurrency 12 --json

# 5. Offline cost estimation, agent cheat sheet, and warm stdio MCP server:
gemini-decision-tool pricing cost --tokens 2500 --requests 100
gemini-decision-tool pricing rates
gemini-decision-tool guide
gemini-decision-tool mcp
```

Custom policy packs are discovered from `.decisions/<name>.json` and `~/.config/gemini-decision-tool/policies/<name>.json` (or passed as a file path).
