"""
Meshy AI — List tasks (Meshy API v2: one task route for every type)

Usage:
  python meshy_list_tasks.py                    # Newest tasks of every type
  python meshy_list_tasks.py text-to-3d         # Specific type
  python meshy_list_tasks.py image-to-3d --page 2 --size 20
"""

import argparse
import json
from meshy_client import list_tasks

TYPES = ["text-to-3d", "image-to-3d", "multi-image-to-3d", "retexture", "remesh", "convert", "resize", "uv-unwrap",
         "model-edit", "rig", "rig-check", "animate", "text-to-motion", "video-to-motion", "text-to-image",
         "image-to-image", "print-multi-color", "print-repair", "print-split", "relief", "print-analyze"]


def print_task(task):
    tid = task.get("id", "?")
    status = task.get("status", "?")
    progress = task.get("progress") or 0
    prompt = ((task.get("input") or {}).get("prompt") or task.get("prompt") or "")[:60]
    ttype = task.get("type", "?")
    has_textures = any(any(v for v in (t or {}).values()) for t in (task.get("texture_urls") or []))
    tex_marker = " [TEX]" if has_textures else ""
    print(f"  {tid}  {status:12s} {progress:3d}%  {ttype:25s}{tex_marker}  {prompt}")


def main():
    parser = argparse.ArgumentParser(description="Meshy List Tasks (API v2)")
    parser.add_argument("type", nargs="?", choices=TYPES, help="Task type to list (default: all types)")
    parser.add_argument("--page", type=int, default=1)
    parser.add_argument("--size", type=int, default=10, help="Tasks per page (max 100)")
    parser.add_argument("--json", action="store_true", help="Output raw JSON")

    args = parser.parse_args()

    tasks = list_tasks(args.type, args.page, min(100, args.size))
    if not tasks:
        print("No tasks.")
        return
    print(f"\n=== {(args.type or 'all types').upper()} ({len(tasks)} tasks) ===")
    if args.json:
        print(json.dumps(tasks, indent=2))
    else:
        for task in tasks:
            print_task(task)


if __name__ == "__main__":
    main()
