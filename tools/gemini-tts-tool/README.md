# gemini-tts-tool

Native macOS CLI and stdio MCP server for **Google Gemini Text-to-Speech** (30 voices, natural-language style control, named character profiles, multi-speaker dialogues, and strictly uncompressed 48 kHz / 24 kHz PCM WAV output), written in **Blood `0.0.25`** on top of `blood-gemini` with zero Python, NumPy, or SoXR dependencies.

## Highlights
- **Single signed arm64 binary (~3.3 MB)** replacing 238 MB of Python 3.15 + `google-genai` + `numpy` + `soxr` + `pyyaml` venvs.
- **Pure-Blood VHQ 24 kHz → 48 kHz upsampling**: 127-tap Kaiser β=10.5 linear-phase halfband FIR (`>= 104.5 dB` stopband attenuation) with `-2.0 dB` headroom trim to prevent inter-sample clipping on hot Gemini 3.8 transients.
- **100% CLI parity** with `video-studio`: `synthesize`, `render` (`~/.config/gemini-tts/profiles.yaml` + `GEMINI_TTS_PROFILES`), `multi-voice`, `list-voices`, `list-models`, `list-profiles`, plus `guide` and warm-pool stdio `mcp`.

## Build & Install
```sh
make pipeline
make install
```
