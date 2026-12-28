# gemini-nano-banana-tool

Native **Blood 0.0.25** macOS CLI and stdio MCP server for Google's **Gemini Nano Banana** image generation and editing models, built on the shared [`blood-gemini`](../blood-gemini) SDK and Blood's native `image` package (zero Python, zero Pillow, zero Homebrew dylibs).

## Models

| Alias | Model ID | Resolutions | Features | Pricing |
|---|---|---|---|---|
| `lite` | `gemini-3.1-flash-lite-image` | 1K | Fastest & cheapest, 10 aspect ratios, up to 14 refs | ~$30/1M tokens (~$0.034/img) |
| `2.1` | `gemini-nano-banana-2.1` *(default)* | 1K, 2K, 4K | Workhorse, 14 aspect ratios, web + image search, up to 14 refs | ~$30/1M tokens (~$0.034/img) |
| `flash` | `gemini-3.1-flash-image` | 512, 1K, 2K, 4K | Speed + quality, 14 aspect ratios, web + image search | ~$60/1M tokens (~$0.067/img) |
| `pro` | `gemini-3-pro-image` | 1K, 2K, 4K | Pro asset production & best text rendering, 10 aspect ratios | ~$120/1M tokens (~$0.134/img) |

## Quick Start

```sh
export GEMINI_API_KEY="your-api-key"

# Text-to-image (auto-converts natively to .png, .jpg, .webp, .gif, .bmp)
gemini-nano-banana-tool generate "A cat in a wizard hat" -o cat.png
gemini-nano-banana-tool generate "Epic vista" -o wide.webp -a 16:9 -r 4K
gemini-nano-banana-tool generate "Weather in Amsterdam today" -o weather.png --search

# Reference images (up to 14)
gemini-nano-banana-tool generate "Put this dress on the model" -o out.png -i dress.jpg -i model.jpg

# Natural-language image editing
gemini-nano-banana-tool edit "Add sunglasses" -i cat.png -o cool_cat.png

# Multi-turn chat with session & thought-signature continuity
gemini-nano-banana-tool chat "Draw a modern kitchen" -o ./session --session kitchen.json
gemini-nano-banana-tool chat "Add a copper espresso machine" -o ./session --session kitchen.json

# Prompt enhancement & templates
gemini-nano-banana-tool promptgen "wizard cat" -t photorealistic
gemini-nano-banana-tool promptgen --list-templates

# Async Batch API (50% cost)
gemini-nano-banana-tool batch submit -f prompts.txt --dry-run
gemini-nano-banana-tool batch submit -f prompts.txt -r 4K -a 16:9
gemini-nano-banana-tool batch status batches/123456
gemini-nano-banana-tool batch results batches/123456 -o ./out
gemini-nano-banana-tool batch list

# Discovery, native image inspection & agent guide
gemini-nano-banana-tool list-models [--json]
gemini-nano-banana-tool list-aspect-ratios [-m MODEL] [--json]
gemini-nano-banana-tool info cat.png [--json]
gemini-nano-banana-tool guide
```

## Native Stdio MCP Server

Run `gemini-nano-banana-tool mcp` (configured in `.mcp.json`) to expose 10 strict-schema tools over a single warm HTTP/TLS pool:

`generate_image`, `edit_image`, `enhance_prompt`, `inspect_image`, `list_models`, `list_aspect_ratios`, `list_templates`, `batch_submit`, `batch_status`, `batch_list`.

## Build & Verify

```sh
make pipeline   # doctor -> lock -> check -> lint -> quality -> test -> build -> dist -> dist-verify -> security
make install    # installs signed native binary to ~/.local/bin/gemini-nano-banana-tool
```
