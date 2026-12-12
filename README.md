# Remixel MCP Examples & Live Visual Demos

[![M8ven Score](https://m8ven.ai/badge/mcp/jakekinchen-remixel-mcp-examples-wzsdtu?v=cbc49cd010fe478688167cc850aa87be)](https://m8ven.ai/mcp/jakekinchen-remixel-mcp-examples-wzsdtu?s=readme)

Public setup guide, worked MCP workflows, WGSL shader sample, and genuine preview demos for **[Remixel](https://remixel.app/)** — a native, local-first live visuals and music visualizer app for **Mac (macOS 14.0+)**, **iPhone & iPad (iOS/iPadOS 17.4+)**, and **Apple TV (*Remixel Display*, tvOS 17.0+)**.

![Remixel macOS workspace showing the preset library, Dream Flow in Preview, and visual chat](media/remixel-workspace.webp)

## What Remixel Does

- **Native macOS audio reactivity (no BlackHole or Loopback required):** Uses macOS Core Audio process-output capture to react directly to Spotify, Apple Music, Rekordbox, Serato, Traktor, djay Pro, or the Mac's system mix, plus Microphone input.
- **Free local Mac MCP server:** Connect Codex, Claude Desktop, Claude Code, Cursor, or another local stdio MCP client to author single-pass or multipass WGSL shaders, inspect native Metal preview frames under silence and synthetic beat audio, and save verified visuals to your personal library—with no Remixel subscription or extra API key.
- **Room & stage outputs:** Separate fullscreen audience Canvas window, native Apple TV playback (*Remixel Display*), iPhone remote live-session control, Philips Hue Bridge sync (*Follow Visual* or *Follow Music*, no HDMI Sync Box required), 1920 × 1080 Syphon output (`Remixel – Canvas`, targeting 60 fps), macOS `.saver` screensaver export, and portable single-pass WGSL shader export.

## Connect an MCP Client in Under Two Minutes

No npm package install or source checkout is required. Remixel bundles its local stdio MCP adapter inside the signed macOS app.

1. Get Remixel for Mac free (email-delivered license via Polar, no card or subscription): **https://remixel.app/download**
2. Open **Remixel → Settings → Integrations** on macOS 14.0+.
3. Pick your client:
   - **Connect Codex:** Registers a uniquely named local stdio MCP server in Codex's standard MCP configuration. Start a new chat or refresh MCP connections.
   - **Install for Claude:** Creates a local `.mcpb` extension that launches the adapter inside your installed `Remixel.app` (no Node.js install required). Complete installation in Claude Desktop, enable Remixel for the chat, and approve tools.
   - **Add another MCP client:** Copies the exact local stdio command and arguments for Claude Code, Cursor, or any standard local stdio MCP client.

Full setup reference & FAQ: **https://remixel.app/mcp**

## API v1 Tool Inventory (16 Tools)

| Tool | Base Permission | Purpose |
| --- | --- | --- |
| `get_runtime_info` | `gallery:read` | Reports native readiness, capabilities, audio fixtures, and per-tool availability. |
| `search_gallery` | `gallery:read` | Searches bundled and personal visuals by title or visual brief and surfaces remixable controls. |
| `inspect_visual` | `gallery:read` | Reads builder controls, voices, audio specs, or full WGSL document source on demand. |
| `get_authoring_context` | `source:read` | Returns ordered next actions, shader contract, and topic guides (`controls`, `audio`, `multipass`, `editing`). |
| `list_drafts` | `gallery:read` | Lists private drafts owned by the connection with revision counts and save readiness. |
| `create_draft` | `drafts:write` | Starts a new private WGSL draft or forks an exact bundled or saved revision. |
| `update_draft` | `drafts:write` | Applies full source replacement or atomic exact-match edits and builder patches. |
| `set_draft_asset` | `drafts:write` | Attaches sanitized PNG, JPEG, WebP, HEIC (up to 12 MiB), or SVG (up to 1 MiB) textures. |
| `review_draft` | `previews:read` | Compiles, captures native Metal frames (`silence` + `synthetic_loud`), runs admission gates, and returns optional control sheets and Metal GPU timing. |
| `validate_draft` | `drafts:write` | Runs native compiler and admission validation for compact diagnostics without images. |
| `capture_visual_preview` | `previews:read` | Captures a single silent preview frame for a compile-ready revision before full admission. |
| `compare_visuals` | `previews:read` | Renders two or three exact candidates side by side across chosen timestamps and audio fixtures. |
| `save_visual` | `gallery:write` | Commits a save-validated revision to your personal My Visuals library (and reports iCloud sync state). |
| `show_visual` | `canvas:write` | Optionally switches the live Mac Canvas using optimistic `expectedCanvasRevision` locking. |
| `get_operation` | `gallery:read` | Waits for or recovers a long-running job by operation ID or idempotency key. |
| `cancel_operation` | `gallery:read` | Cancels an active background job cleanly after GPU work drains. |

## Repository Contents

- [`examples/mcp-workflows.md`](examples/mcp-workflows.md) — Worked prompt patterns, 7 native admission gates, and local security/storage boundaries.
- [`examples/dream-flow.wgsl`](examples/dream-flow.wgsl) — Reference WGSL shader excerpt (`Dream Flow`) showing Remixel's uniform, control-slider, and audio-lane conventions.
- [`media/remixel-room-demo-15s.mp4`](media/remixel-room-demo-15s.mp4) — 15-second Mac + Apple TV + Philips Hue room visual demo.
- [`media/remix-and-adjust.mp4`](media/remix-and-adjust.mp4) — Recorded remixing and live adjustment workflow demo.
- [`media/mosaic-prism-10s-silent-hero.mp4`](media/mosaic-prism-10s-silent-hero.mp4) — 10-second recorded `Mosaic Prism` visual output clip.
- [`media/room-story.jpg`](media/room-story.jpg) — Room display visual still.

## Official Links

- **Website:** https://remixel.app/
- **Download & Pricing:** https://remixel.app/download
- **Mac MCP Setup Guide:** https://remixel.app/mcp
- **Compare Mac & Apple TV Visualizers:** https://remixel.app/compare
- **Setup Guides:** https://remixel.app/guides
- **iPhone & iPad App Store:** https://apps.apple.com/app/id6818629505
- **Apple TV (*Remixel Display*) App Store:** https://apps.apple.com/app/id6823656912
- **macOS Release Artifacts:** https://github.com/jakekinchen/remixel-releases

---

*Documentation and example workflows for Remixel. Bundled visual previews and shader reference © 2026 Jake Kinchen, provided for reference with Remixel.*
