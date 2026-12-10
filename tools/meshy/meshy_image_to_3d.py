"""
Meshy AI — Image to 3D (Meshy API v2)

Usage:
  # From local file
  python meshy_image_to_3d.py ./character.png --pose t-pose --output ./output

  # From URL
  python meshy_image_to_3d.py "https://example.com/img.png" --pose t-pose --output ./output

  # Multiple images (1-4)
  python meshy_image_to_3d.py front.png side.png back.png --pose t-pose --multi --output ./output

v2 notes: a texture model is required unless --no-texture (default meshy-7, the closest match to v1 results);
"--model-type smart-topology" now means ai_model meshy-smart-topology-latest; v2 returns GLB only unless
--formats asks for more.
"""

import argparse
import os
import sys
from meshy_client import post, poll_task, task_id_of, download_task_models, image_to_base64, AI_MODELS, FORMATS, V2

MULTI_AI_MODELS = ["latest", "meshy-standard-latest", "meshy-7.5", "meshy-7.1", "meshy-6", "meshy-6-lite"]


def _image(src: str) -> str:
    return image_to_base64(src) if os.path.isfile(src) else src


def create_single(args) -> str:
    payload = {"image_url": _image(args.images[0])}
    _add_common_params(payload, args, multi=False)
    print("Creating image-to-3D task...")
    task_id = task_id_of(post(f"{V2}/image-to-3d", payload))
    print(f"Task ID: {task_id}")
    return task_id


def create_multi(args) -> str:
    urls = [_image(img) for img in args.images]
    payload = {"image_urls": urls}
    _add_common_params(payload, args, multi=True)
    print(f"Creating multi-image-to-3D task ({len(urls)} images)...")
    task_id = task_id_of(post(f"{V2}/multi-image-to-3d", payload))
    print(f"Task ID: {task_id}")
    return task_id


def _add_common_params(payload, args, multi: bool):
    if args.symmetry:
        print("note: --symmetry is not part of Meshy API v2 and is ignored", file=sys.stderr)
    ai_model = args.ai_model
    if args.model_type == "smart-topology" and not ai_model and not multi:
        ai_model = "meshy-smart-topology-latest"
    if ai_model:
        if multi and ai_model not in MULTI_AI_MODELS:
            print(f"ERROR: multi-image-to-3d does not take --ai-model {ai_model}", file=sys.stderr)
            sys.exit(2)
        payload["ai_model"] = ai_model
    if args.pose:
        payload["pose_mode"] = args.pose
    if args.topology or args.polycount:
        payload["should_remesh"] = True
    if args.topology:
        payload["topology"] = args.topology
    if args.polycount:
        payload["target_polycount"] = args.polycount
    if args.geometry_resolution:
        payload["geometry_resolution"] = args.geometry_resolution
    if args.no_texture:
        payload["should_texture"] = False
    else:
        tm = args.texture_model
        if multi and tm == "meshy-6-lite":
            tm = "meshy-7"                      # multi-image takes meshy-7 / meshy-n1 only
        payload["texture_model"] = tm
        if args.enable_pbr:
            payload["enable_pbr"] = True
        if args.texture_prompt:
            payload["texture_prompt"] = args.texture_prompt
    if args.formats:
        payload["target_formats"] = args.formats
    if args.auto_size:
        payload["auto_size"] = True
    if args.origin:
        payload["origin_at"] = args.origin
    if args.no_enhancement:
        payload["image_enhancement"] = False


def main():
    parser = argparse.ArgumentParser(description="Meshy Image to 3D (API v2)")
    parser.add_argument("images", nargs="+", help="Image path(s) or URL(s)")
    parser.add_argument("--multi", action="store_true", help="Use multi-image endpoint (1-4 images)")
    parser.add_argument("--pose", choices=["t-pose", "a-pose"], help="Pose mode")
    parser.add_argument("--model-type", choices=["standard", "smart-topology"],
                        help="smart-topology = ai_model meshy-smart-topology-latest")
    parser.add_argument("--ai-model", choices=AI_MODELS)
    parser.add_argument("--texture-model", choices=["meshy-7", "meshy-n1", "meshy-6-lite"], default="meshy-7")
    parser.add_argument("--topology", choices=["quad", "triangle"])
    parser.add_argument("--polycount", type=int, help="Target polycount (100-300000)")
    parser.add_argument("--geometry-resolution", choices=["standard", "2k", "4k"])
    parser.add_argument("--symmetry", help=argparse.SUPPRESS)      # v1 only, ignored
    parser.add_argument("--enable-pbr", action="store_true")
    parser.add_argument("--texture-prompt", help="Texture guidance (max 600 chars)")
    parser.add_argument("--no-texture", action="store_true", help="Skip texture generation")
    parser.add_argument("--no-enhancement", action="store_true", help="Disable image enhancement")
    parser.add_argument("--formats", nargs="+", choices=FORMATS)
    parser.add_argument("--auto-size", action="store_true")
    parser.add_argument("--origin", choices=["bottom", "center"])
    parser.add_argument("--output", "-o", default=".", help="Output directory")
    parser.add_argument("--name", "-n", help="Output filename prefix")
    parser.add_argument("--no-download", action="store_true")
    parser.add_argument("--no-wait", action="store_true")

    args = parser.parse_args()

    if args.multi or len(args.images) > 1:
        task_id = create_multi(args)
    else:
        task_id = create_single(args)

    if args.no_wait:
        print(f"Task queued: {task_id}")
        return

    print("Waiting for generation...")
    task = poll_task(task_id, timeout=900)
    name = args.name or "model"

    if not args.no_download:
        download_task_models(task, args.output, name, args.formats or ["glb"])


if __name__ == "__main__":
    main()
