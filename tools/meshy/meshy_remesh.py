"""
Meshy AI — Remesh (optimize/retopologize 3D model, Meshy API v2)

Usage:
  # From task ID
  python meshy_remesh.py --task-id TASK_ID --polycount 10000 --output ./output

  # From local model
  python meshy_remesh.py --model ./model.glb --polycount 5000 --topology quad --output ./output

  # Remesh, then resize to 1.8 m standing on its feet
  python meshy_remesh.py --task-id TASK_ID --polycount 8000 --resize-height 1.8 --origin bottom --output ./output

  # Format conversion only
  python meshy_remesh.py --task-id TASK_ID --convert-only --formats glb fbx --output ./output

v2 split v1's remesh options into separate tasks: Remesh (topology, polycount) -> Resize (height, auto size,
origin) -> Convert (formats only). This script chains them for you.
"""

import argparse
import os
from meshy_client import post, poll_task, task_id_of, download_task_models, model_to_base64, V2


def _run(endpoint: str, payload: dict, label: str, no_wait: bool):
    print(f"Creating {label} task...")
    task_id = task_id_of(post(f"{V2}/{endpoint}", payload))
    print(f"Task ID: {task_id}")
    if no_wait:
        return task_id, None
    print(f"Waiting for {label}...")
    return task_id, poll_task(task_id)


def main():
    parser = argparse.ArgumentParser(description="Meshy Remesh (API v2)")
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--task-id", help="Input task ID")
    group.add_argument("--model", help="Path or URL to 3D model")

    parser.add_argument("--topology", choices=["quad", "triangle"])
    parser.add_argument("--polycount", type=int, help="Target polycount (100-300000)")
    parser.add_argument("--resize-height", type=float, help="Resize to height in meters (Resize task)")
    parser.add_argument("--auto-size", action="store_true", help="AI estimates real-world height (Resize task)")
    parser.add_argument("--origin", choices=["bottom", "center"], help="Origin (Resize task)")
    parser.add_argument("--convert-only", action="store_true", help="Only convert format (Convert task)")
    parser.add_argument("--formats", nargs="+", choices=["glb", "obj", "fbx", "stl", "usdz", "blend"])
    parser.add_argument("--output", "-o", default=".", help="Output directory")
    parser.add_argument("--name", "-n", help="Output filename prefix")
    parser.add_argument("--no-download", action="store_true")
    parser.add_argument("--no-wait", action="store_true")

    args = parser.parse_args()

    source = {}
    if args.task_id:
        source["input_task_id"] = args.task_id
    elif args.model:
        source["model_url"] = model_to_base64(args.model) if os.path.isfile(args.model) else args.model
    formats = args.formats or ["glb"]

    if args.convert_only:
        _tid, task = _run("convert", {**source, "target_formats": formats}, "convert", args.no_wait)
    else:
        payload = dict(source)
        if args.topology:
            payload["topology"] = args.topology
        if args.polycount:
            payload["target_polycount"] = args.polycount
        if args.formats:
            payload["target_formats"] = args.formats
        resize = args.resize_height or args.auto_size or args.origin
        tid, task = _run("remesh", payload, "remesh", args.no_wait and not resize)
        if resize:
            rp = {"input_task_id": tid}
            if args.resize_height:
                rp["resize_height"] = args.resize_height
            if args.auto_size:
                rp["auto_size"] = True
            if args.origin:
                rp["origin_at"] = args.origin
            _tid, task = _run("resize", rp, "resize", args.no_wait)
    if task is None:
        return

    name = args.name or "remeshed"
    if not args.no_download:
        download_task_models(task, args.output, name, formats)


if __name__ == "__main__":
    main()
