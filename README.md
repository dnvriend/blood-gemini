# blood-gemini

Shared native Blood `0.0.25` SDK for Google Gemini REST APIs (`v1beta` and `v1alpha`).

## Packages
- **`pkg/core` (`gemini_core`, `caps: []`)**: error taxonomy, JSON/formatting helpers, MIME tables, `Label=path` parser, SIMD base64 encode/decode, native Lanczos JPEG downscaling + RGBA flatten (`image`), uncompressed PCM WAV codec, and a 127-tap Kaiser β=10.5 VHQ 24 kHz → 48 kHz upsampler (-104.5 dB stopband, -2.0 dB headroom trim).
- **`pkg/client` (`gemini_client`)**: pooled `http.Client` wrapper with `GEMINI_API_KEY` / `GOOGLE_API_KEY` auth, automatic retry on transient `429`/`503`/`504`, concurrent batching (`execute_all`), Files API resumable uploads, `generateContent`, `decisions`, and `interactions`.

## Verify
```sh
make pipeline
```
