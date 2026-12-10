# Meshy tools (Meshy API v2)

Python CLI wrappers for [Meshy AI](https://www.meshy.ai/) 3D generation. They call **Meshy API v2**
(`https://api.meshy.ai/openapi/v2/`). Meshy's v1 routes get no new features after 2027-01-15 and stop
working on 2027-03-15 ([migration guide](https://docs.meshy.ai/en/api/migrate-to-v2)).

Key: `server/config/mcp_servers.json` → `meshy._api_key` (git-ignored), or the `MESHY_API_KEY` environment
variable. Needs `requests`.

| Script | What it does |
|---|---|
| `meshy_text_to_3d.py generate "prompt"` | One call: textured model |
| `meshy_text_to_3d.py preview "prompt" [--refine]` | Untextured mesh (`should_texture: false`); `--refine` textures it right after |
| `meshy_text_to_3d.py refine TASK_ID` | Textures an untextured mesh with a Retexture task |
| `meshy_image_to_3d.py img.png [more.png ...]` | Image(s) → 3D (2-4 images use multi-image-to-3d) |
| `meshy_retexture.py --task-id ID --style "..."` | New textures on an existing model |
| `meshy_remesh.py --task-id ID --polycount N` | Remesh; `--resize-height/--auto-size/--origin` chain a Resize task, `--convert-only` runs Convert |
| `meshy_rigging.py --task-id ID` | Auto-rig (1.7 m, `meshyrig` bones unless `--height/--skeleton`) |
| `meshy_animation.py RIG_TASK_ID ACTION_ID` | Animate a rigged model |
| `meshy_text_to_image.py "prompt"` | Concept / reference images |
| `meshy_list_tasks.py [type]` | Newest tasks (all types or one) |
| `meshy_balance.py` | Credit balance (free) |
| `batch_garments.py`, `batch_reusable_assets.py` | Batch jobs used by Auto Game Builder |

Every script takes `--output DIR`, `--name PREFIX`, `--no-wait`, `--no-download`.

## What changed from v1 (2026-12-10)

- Create calls answer with the full task object (`id`); every task is read on one route,
  `GET /openapi/v2/tasks/{id}`, and results live under `output` (`meshy_client.normalize()` copies them to the
  top level, so code that read `task["model_urls"]` keeps working).
- Text to 3D `mode: preview / refine` is retired: one call makes a textured model; a separate texture step is an
  untextured mesh + Retexture.
- `texture_model` is required for textured Image to 3D, Text to 3D and Retexture (default here `meshy-7`, the
  closest match to v1 textures). Retexture's `ai_model` / `text_style_prompt` / `image_style_url` /
  `enable_original_uv` became `texture_model` / `texture_prompt` / `texture_image_url` / `uv_mode`.
- Removed parameters return `400 parameter_unknown` on v2: `art_style`, `symmetry_mode`, Image to 3D
  `model_type` (smart topology is now `ai_model: meshy-smart-topology-latest`), and Remesh's resize / origin /
  convert options (now separate Resize and Convert tasks). The old CLI flags `--art-style` / `--symmetry` are
  still accepted and ignored with a note.
- Retired models: `meshy-5` (2026-10-10), `lowpoly` / `meshy-t1` (2026-11-30); `meshy-7` as a geometry model
  retires 2026-12-31 (it stays a texture model).
- Rigging: `height_meters` has no server default any more (1.7 is sent); v2's default skeleton is `mixamo`, these
  tools keep v1's `meshyrig` unless `--skeleton` says otherwise.
- Text to Image: v2's default background is transparent; `meshy_text_to_image.py` keeps v1's opaque one unless
  `--transparent`.
