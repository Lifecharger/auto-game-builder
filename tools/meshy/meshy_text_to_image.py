"""
Meshy AI — Text to Image (generate concept art / reference images, Meshy API v2)

Usage:
  python meshy_text_to_image.py "A fantasy elf warrior" --pose t-pose --output ./output

  # Multi-view (front/side/back)
  python meshy_text_to_image.py "A fantasy elf warrior" --multi-view --output ./output

  # Pro model / any v2 model
  python meshy_text_to_image.py "A fantasy elf warrior" --pro --output ./output
  python meshy_text_to_image.py "A fantasy elf warrior" --model gpt-image-2 --output ./output

v2 notes: the background is transparent by default on v2; this tool keeps v1's opaque background unless
--transparent.
"""

import argparse
import os
from meshy_client import post, poll_task, task_id_of, download_model, V2

IMAGE_MODELS = ["nano-banana", "nano-banana-2", "nano-banana-2-lite", "nano-banana-2-1", "nano-banana-pro",
                "gpt-image-2", "gpt-image-2-5-flare", "gpt-image-2-5-sunburst", "gpt-image-2-6-flare",
                "gpt-image-2-6-sunburst"]


def main():
    parser = argparse.ArgumentParser(description="Meshy Text to Image (API v2)")
    parser.add_argument("prompt", help="Image description")
    parser.add_argument("--pose", choices=["t-pose", "a-pose"], help="Pose mode")
    parser.add_argument("--multi-view", action="store_true", help="Generate multi-angle views")
    parser.add_argument("--pro", action="store_true", help="Use nano-banana-pro model")
    parser.add_argument("--model", choices=IMAGE_MODELS, help="Any v2 image model (overrides --pro)")
    parser.add_argument("--aspect", choices=["1:1", "16:9", "9:16", "4:3", "3:4", "3:2", "2:3"], default="1:1")
    parser.add_argument("--transparent", action="store_true", help="Transparent background (v2 default)")
    parser.add_argument("--output", "-o", default=".", help="Output directory")
    parser.add_argument("--name", "-n", help="Output filename prefix")
    parser.add_argument("--no-download", action="store_true")
    parser.add_argument("--no-wait", action="store_true")

    args = parser.parse_args()

    payload = {
        "ai_model": args.model or ("nano-banana-pro" if args.pro else "nano-banana"),
        "prompt": args.prompt,
        "background": "transparent" if args.transparent else "opaque",
    }
    if args.pose:
        payload["pose_mode"] = args.pose
    if args.multi_view:
        payload["generate_multi_view"] = True
    elif args.aspect != "1:1":
        payload["aspect_ratio"] = args.aspect

    print(f"Creating text-to-image: {args.prompt[:80]}...")
    task_id = task_id_of(post(f"{V2}/text-to-image", payload))
    print(f"Task ID: {task_id}")

    if args.no_wait:
        return

    print("Waiting for generation...")
    task = poll_task(task_id)
    name = args.name or "image"

    if not args.no_download:
        os.makedirs(args.output, exist_ok=True)
        image_urls = task.get("image_urls") or []
        for i, url in enumerate(image_urls):
            suffix = f"_view{i}" if len(image_urls) > 1 else ""
            download_model(url, os.path.join(args.output, f"{name}{suffix}.png"))


if __name__ == "__main__":
    main()
