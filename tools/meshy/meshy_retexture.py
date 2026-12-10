"""
Meshy AI — Retexture (apply new textures to an existing 3D model, Meshy API v2)

Usage:
  # From task ID
  python meshy_retexture.py --task-id TASK_ID --style "medieval stone texture" --output ./output

  # From local model file
  python meshy_retexture.py --model ./model.glb --style "cartoon colorful" --output ./output

  # From style image
  python meshy_retexture.py --task-id TASK_ID --style-image ./reference.png --output ./output

v2 notes: texture_model is required (default meshy-7); --keep-uv = uv_mode "preserve", --no-keep-uv =
"regenerate", neither = v2's "auto".
"""

import argparse
import os
from meshy_client import post, poll_task, task_id_of, download_task_models, model_to_base64, image_to_base64, FORMATS, V2


def main():
    parser = argparse.ArgumentParser(description="Meshy Retexture (API v2)")
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--task-id", help="Input task ID from prior 3D generation")
    group.add_argument("--model", help="Path or URL to 3D model file")

    style_group = parser.add_mutually_exclusive_group(required=True)
    style_group.add_argument("--style", help="Text style prompt (max 600 chars)")
    style_group.add_argument("--style-image", help="Style reference image path or URL")

    parser.add_argument("--texture-model", "--ai-model", dest="texture_model",
                        choices=["meshy-7", "meshy-n1", "meshy-6-lite"], default="meshy-7",
                        help="Texture model (v2 name; --ai-model is the old spelling)")
    parser.add_argument("--enable-pbr", action="store_true")
    uv = parser.add_mutually_exclusive_group()
    uv.add_argument("--keep-uv", action="store_true", help="Preserve the original UVs (uv_mode preserve)")
    uv.add_argument("--no-keep-uv", action="store_true", help="Make new UVs (uv_mode regenerate)")
    parser.add_argument("--texture-resolution", choices=["2k", "4k", "8k"])
    parser.add_argument("--formats", nargs="+", choices=FORMATS)
    parser.add_argument("--output", "-o", default=".", help="Output directory")
    parser.add_argument("--name", "-n", help="Output filename prefix")
    parser.add_argument("--no-download", action="store_true")
    parser.add_argument("--no-wait", action="store_true")

    args = parser.parse_args()

    payload = {"texture_model": args.texture_model}
    if args.task_id:
        payload["input_task_id"] = args.task_id
    elif args.model:
        payload["model_url"] = model_to_base64(args.model) if os.path.isfile(args.model) else args.model

    if args.style:
        payload["texture_prompt"] = args.style
    elif args.style_image:
        payload["texture_image_url"] = (image_to_base64(args.style_image) if os.path.isfile(args.style_image)
                                        else args.style_image)

    if args.enable_pbr:
        payload["enable_pbr"] = True
    if args.keep_uv:
        payload["uv_mode"] = "preserve"
    elif args.no_keep_uv:
        payload["uv_mode"] = "regenerate"
    if args.texture_resolution:
        payload["texture_resolution"] = args.texture_resolution
    if args.formats:
        payload["target_formats"] = args.formats

    print("Creating retexture task...")
    task_id = task_id_of(post(f"{V2}/retexture", payload))
    print(f"Task ID: {task_id}")

    if args.no_wait:
        return

    print("Waiting for retexture...")
    task = poll_task(task_id, timeout=900)
    name = args.name or "retextured"

    if not args.no_download:
        download_task_models(task, args.output, name, args.formats or ["glb"])


if __name__ == "__main__":
    main()
