"""
Meshy AI — Text to 3D (Meshy API v2)

v2 retires the preview/refine pair (stops working 2027-03-15): one call makes the textured model. The old
commands still work here: "preview" makes the untextured mesh (should_texture false) and "refine" textures it
with a Retexture task, which is the v2 way to texture in a second step.

Usage:
  # One call: textured model
  python meshy_text_to_3d.py generate "A fantasy sword" --pose t-pose --output ./output

  # Untextured mesh, then texture it later
  python meshy_text_to_3d.py preview "A fantasy sword" --pose t-pose --output ./output
  python meshy_text_to_3d.py refine PREVIEW_TASK_ID --texture-prompt "worn steel, leather grip" --output ./output

  # Untextured mesh + texture right after (same as the old preview --refine)
  python meshy_text_to_3d.py preview "A fantasy sword" --refine --output ./output
"""

import argparse
import sys
from meshy_client import (post, poll_task, get_task, task_id_of, download_task_models,
                          AI_MODELS, TEXTURE_MODELS, FORMATS, V2)

ENDPOINT = f"{V2}/text-to-3d"


def _geometry(payload, args):
    for old in ("art_style", "symmetry"):    # v1 flags: v2 rejects them (400 parameter_unknown), so they are dropped
        if getattr(args, old, None):
            print(f"note: --{old.replace('_', '-')} is not part of Meshy API v2 and is ignored", file=sys.stderr)
    if args.pose:
        payload["pose_mode"] = args.pose
    if args.model_type:
        payload["model_type"] = args.model_type
    if args.ai_model:
        payload["ai_model"] = args.ai_model
    if args.topology or args.polycount:
        payload["should_remesh"] = True
    if args.topology:
        payload["topology"] = args.topology
    if args.polycount:
        payload["target_polycount"] = args.polycount
    if args.geometry_resolution:
        payload["geometry_resolution"] = args.geometry_resolution
    if args.formats:
        payload["target_formats"] = args.formats
    if args.auto_size:
        payload["auto_size"] = True
    if args.origin:
        payload["origin_at"] = args.origin


def create_generate(args) -> str:
    payload = {"prompt": args.prompt, "texture_model": args.texture_model}
    _geometry(payload, args)
    if args.enable_pbr:
        payload["enable_pbr"] = True
    if args.texture_prompt:
        payload["texture_prompt"] = args.texture_prompt
    print(f"Creating textured model: {args.prompt[:80]}...")
    task_id = task_id_of(post(ENDPOINT, payload))
    print(f"Task ID: {task_id}")
    return task_id


def create_preview(args) -> str:
    payload = {"prompt": args.prompt, "should_texture": False}
    _geometry(payload, args)
    print(f"Creating untextured mesh: {args.prompt[:80]}...")
    task_id = task_id_of(post(ENDPOINT, payload))
    print(f"Task ID: {task_id}")
    return task_id


def create_refine(preview_task_id: str, args) -> str:
    """Texture an untextured mesh with a Retexture task (v2 cannot refine a one-call task)."""
    prompt = args.texture_prompt
    if not prompt:   # texture it after the prompt the mesh was made from
        prompt = ((get_task(preview_task_id).get("input") or {}).get("prompt") or "")[:600]
    payload = {"input_task_id": preview_task_id, "texture_model": args.texture_model, "texture_prompt": prompt}
    if args.enable_pbr:
        payload["enable_pbr"] = True
    if args.formats:
        payload["target_formats"] = args.formats
    print(f"Texturing {preview_task_id}...")
    task_id = task_id_of(post(f"{V2}/retexture", payload))
    print(f"Texture Task ID: {task_id}")
    return task_id


def _common(p):
    p.add_argument("--texture-model", choices=TEXTURE_MODELS, default="meshy-7")
    p.add_argument("--enable-pbr", action="store_true")
    p.add_argument("--texture-prompt", help="Texture guidance (max 600 chars)")
    p.add_argument("--formats", nargs="+", choices=FORMATS)
    p.add_argument("--output", "-o", default=".", help="Output directory")
    p.add_argument("--name", "-n", help="Output filename prefix")
    p.add_argument("--no-download", action="store_true")
    p.add_argument("--no-wait", action="store_true")


def _shape(p):
    p.add_argument("prompt", help="Object description (max 600 chars)")
    p.add_argument("--pose", choices=["t-pose", "a-pose"], help="Pose mode")
    p.add_argument("--model-type", choices=["standard", "smart-topology"])
    p.add_argument("--ai-model", choices=AI_MODELS)
    p.add_argument("--topology", choices=["quad", "triangle"])
    p.add_argument("--polycount", type=int, help="Target polycount (100-300000)")
    p.add_argument("--geometry-resolution", choices=["standard", "2k", "4k"])
    p.add_argument("--auto-size", action="store_true")
    p.add_argument("--origin", choices=["bottom", "center"])
    p.add_argument("--art-style", help=argparse.SUPPRESS)    # v1 only, ignored
    p.add_argument("--symmetry", help=argparse.SUPPRESS)     # v1 only, ignored


def main():
    parser = argparse.ArgumentParser(description="Meshy Text to 3D (API v2)")
    sub = parser.add_subparsers(dest="mode", required=True)

    p_gen = sub.add_parser("generate", help="One call: textured model")
    _shape(p_gen)
    _common(p_gen)

    p_preview = sub.add_parser("preview", help="Untextured mesh")
    _shape(p_preview)
    _common(p_preview)
    p_preview.add_argument("--refine", action="store_true", help="Texture it right after")

    p_refine = sub.add_parser("refine", help="Texture an untextured mesh (Retexture)")
    p_refine.add_argument("preview_task_id", help="Untextured mesh task ID")
    _common(p_refine)

    args = parser.parse_args()
    formats = args.formats or ["glb"]

    if args.mode == "generate":
        task_id = create_generate(args)
        if args.no_wait:
            print(f"Task queued: {task_id}")
            return
        print("Waiting for the model...")
        task = poll_task(task_id, timeout=900)
        if not args.no_download:
            download_task_models(task, args.output, args.name or "model", formats)

    elif args.mode == "preview":
        task_id = create_preview(args)
        if args.no_wait:
            print(f"Preview task queued: {task_id}")
            return
        print("Waiting for the mesh...")
        task = poll_task(task_id)
        if not args.no_download:
            download_task_models(task, args.output, args.name or "preview", formats)
        if args.refine:
            refine_id = create_refine(task_id, args)
            print("Waiting for the texture...")
            refine_task = poll_task(refine_id, timeout=900)
            if not args.no_download:
                download_task_models(refine_task, args.output, (args.name or "model") + "_refined", formats)

    elif args.mode == "refine":
        refine_id = create_refine(args.preview_task_id, args)
        if args.no_wait:
            print(f"Texture task queued: {refine_id}")
            return
        print("Waiting for the texture...")
        refine_task = poll_task(refine_id, timeout=900)
        if not args.no_download:
            download_task_models(refine_task, args.output, args.name or "refined", formats)


if __name__ == "__main__":
    main()
