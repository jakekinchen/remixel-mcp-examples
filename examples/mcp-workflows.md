# Worked Remixel MCP Authoring Workflows

These workflows match Remixel's API v1 local Mac MCP contract (`Remixel → Settings → Integrations`).

## 1. Fork & Remix a Bundled Preset

Prompt your connected Codex, Claude Desktop, Claude Code, or Cursor session:

> Search my Remixel gallery for a warm geometric look, fork it into a draft, shift the palette toward amber and deep violet with slower motion, run `review_draft` under silence and `synthetic_loud` beat audio with `profile: "save"`, and save it to My Visuals if all seven gates pass.

Typical tool sequence:
1. `get_runtime_info` — confirms native Dawn/Metal readiness and granted scopes.
2. `search_gallery` — returns exact bundled `content:<hex>` references and up to four `remixControls` with useful ranges.
3. `create_draft` — forks the chosen reference into a private draft (does not touch live Canvas).
4. `update_draft` — applies `builderPatch.params` or atomic `source.edits`.
5. `review_draft` — compiles natively, captures frames under `silence` and `synthetic_loud`, and runs the admission gates.
6. `save_visual` — commits the save-validated revision to My Visuals (synced via your private iCloud library).

## 2. Author a New Audio-Reactive WGSL Visual & Profile GPU Frame Time

> Call `get_authoring_context` (including the `controls` and `audio` topics) and author a new audio-reactive WGSL shader with custom density and bloom controls. Review with `performance: true` so we can verify median and p95 Metal GPU frame time, compare it against my saved baseline with `compare_visuals`, and save the winner.

## 3. Attach an Image or SVG Texture

> Attach this SVG emblem to an available texture channel with `set_draft_asset` (base64-encoded PNG/JPEG/WebP/HEIC up to 12 MiB or sanitized SVG up to 1 MiB), blend it into a dark audio-reactive scene, inspect the interactive control sheet so every slider stays visually distinct, and save it to My Visuals.

## 7 Native Admission Gates Checked Before Save

1. `host_contract` — Assembled WGSL compiles against the shader interface and audio declarations.
2. `authoring_contract` — Compiled manifest exposes every canonical editable control and consistent audio semantics.
3. `native_compile` — Live Dawn/Metal renderer compiles and executes the prepared descriptor with no fallback.
4. `preview_motion` — Silent frames are non-black and exhibit visible motion globally or across lit blocks.
5. `preview_determinism` — Repeated captures at the identical time agree within tight pixel bounds.
6. `audio_response` — Audio-enabled drafts animate autonomously in silence and visibly react under `synthetic_loud`.
7. `editable_controls` (`save` profile) — Probes each editable numeric slider away from its default to verify visible effect.

## Local Security & Storage Boundaries

- Credentials live in user-private files (`0600`) with hashed registry tokens.
- Drafts, previews, and saves stay isolated from live stage Canvas unless `canvas:write` is explicitly granted and `show_visual` supplies the exact current `expectedCanvasRevision`.
- Disconnecting a client in **Settings → Integrations** revokes access immediately without removing saved My Visuals items.
