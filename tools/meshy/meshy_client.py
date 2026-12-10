"""
Meshy AI API Client — shared base for all Meshy tools (Meshy API v2).
Handles auth, requests, task polling, downloading.

API v2 (GA 2026-12-02, https://docs.meshy.ai/en/api/migrate-to-v2):
  - every create call is POST /openapi/v2/<endpoint> and answers with the full task object (read "id");
  - every task is read on ONE route: GET /openapi/v2/tasks/{id} (list: GET /openapi/v2/tasks?type=<type>);
  - results live under task["output"] (model_urls, texture_urls, image_urls, rigging/animation URLs).
    normalize() copies them to the top level as well, so older code that read task["model_urls"] keeps working;
  - an unknown parameter is a 400 "parameter_unknown" (v1 silently ignored it).
v1 routes stop working on 2027-03-15.
"""

import os
import sys
import json
import time
import base64
import requests
from pathlib import Path

API_BASE = "https://api.meshy.ai"
V2 = "/openapi/v2"
TASKS = f"{V2}/tasks"

# texture models accepted by v2 (image-to-3d, text-to-3d, retexture); multi-image-to-3d takes meshy-7 / meshy-n1
TEXTURE_MODELS = ["meshy-7", "meshy-n1", "meshy-6-lite"]
# geometry models accepted by v2 text-to-3d / image-to-3d (meshy-5 and lowpoly are retired)
AI_MODELS = ["latest", "meshy-standard-latest", "meshy-7.5", "meshy-7.1", "meshy-6", "meshy-6-lite",
             "meshy-t2.5", "meshy-t2", "meshy-t3-preview", "meshy-smart-topology-latest"]
FORMATS = ["glb", "obj", "fbx", "stl", "usdz"]


def _find_mcp_servers_file() -> Path:
    """Walk up from this file looking for Auto Game Builder's server/config/mcp_servers.json."""
    here = Path(os.path.abspath(__file__)).parent
    for parent in [here, *here.parents]:
        candidate = parent / "server" / "config" / "mcp_servers.json"
        if candidate.is_file():
            return candidate
    # Not found — return the expected path so error messages are still meaningful.
    return here.parents[2] / "server" / "config" / "mcp_servers.json" if len(here.parents) >= 3 else here / "server" / "config" / "mcp_servers.json"


MCP_SERVERS_FILE = _find_mcp_servers_file()


def get_api_key() -> str:
    """Read Meshy API key from Auto Game Builder's mcp_servers.json, falling back to env."""
    if MCP_SERVERS_FILE.is_file():
        with open(MCP_SERVERS_FILE, "r") as f:
            servers = json.load(f)
        key = servers.get("meshy", {}).get("_api_key", "")
        if key:
            return key
    key = os.environ.get("MESHY_API_KEY", "")
    if key:
        return key
    raise RuntimeError(
        "No Meshy API key found. Set it in server/config/mcp_servers.json "
        "under meshy._api_key, or export MESHY_API_KEY."
    )


def headers():
    return {
        "Authorization": f"Bearer {get_api_key()}",
        "Content-Type": "application/json",
    }


def _fail(r):
    """v2 errors: {"type", "code", "message", "doc_url"}; the message names the fix for a v1 parameter."""
    try:
        body = r.json()
        msg = f"{body.get('code') or body.get('type') or ''}: {body.get('message') or r.text}".strip(": ")
    except ValueError:
        msg = r.text
    print(f"ERROR {r.status_code}: {msg}", file=sys.stderr)
    sys.exit(1)


def post(endpoint: str, payload: dict) -> dict:
    """POST a create call; returns the new task object (v2: 202 + task, read its "id")."""
    url = f"{API_BASE}{endpoint}"
    r = requests.post(url, headers=headers(), json=payload, timeout=120)
    if r.status_code >= 400:
        _fail(r)
    return r.json()


def get(endpoint: str, params: dict = None) -> dict:
    url = f"{API_BASE}{endpoint}"
    r = requests.get(url, headers=headers(), params=params, timeout=60)
    if r.status_code >= 400:
        _fail(r)
    return r.json()


def delete(endpoint: str) -> bool:
    url = f"{API_BASE}{endpoint}"
    r = requests.delete(url, headers=headers(), timeout=60)
    return r.status_code < 400


def task_id_of(created: dict) -> str:
    """The id of a task just created (v2: "id"; v1 and Text to 3D also answered {"result": id})."""
    tid = created.get("id") or created.get("result")
    if not isinstance(tid, str):
        print(f"ERROR: no task id in the create answer: {created}", file=sys.stderr)
        sys.exit(1)
    return tid


def normalize(task: dict) -> dict:
    """Copy v2's task["output"] fields (model_urls, texture_urls, image_urls, thumbnail_url, rigged_character_*,
    basic_animations, animation_*) to the top level, where the v1 tools read them."""
    out = task.get("output") or {}
    merged = {**task, **out}
    merged["texture_urls"] = out.get("texture_urls") or task.get("texture_urls") or []
    return merged


def get_task(task_id: str) -> dict:
    return normalize(get(f"{TASKS}/{task_id}"))


def delete_task(task_id: str) -> bool:
    return delete(f"{TASKS}/{task_id}")


def list_tasks(task_type: str = None, page: int = 1, size: int = 10, sort_by: str = "-created_at") -> list:
    params = {"page_num": page, "page_size": size, "sort_by": sort_by}
    if task_type:
        params["type"] = task_type
    data = get(TASKS, params)
    return [normalize(t) for t in (data.get("data") or [])]


def balance() -> dict:
    return get(f"{V2}/balance")


def image_to_base64(path: str) -> str:
    p = Path(path)
    ext = p.suffix.lower()
    mime = "image/png" if ext == ".png" else "image/jpeg"
    data = p.read_bytes()
    b64 = base64.b64encode(data).decode()
    return f"data:{mime};base64,{b64}"


def model_to_base64(path: str) -> str:
    data = Path(path).read_bytes()
    b64 = base64.b64encode(data).decode()
    return f"data:application/octet-stream;base64,{b64}"


def poll_task(endpoint_or_id: str, task_id: str = None, interval: int = 10, timeout: int = 600) -> dict:
    """Wait for a task on the v2 task route and return it normalized.
    poll_task(task_id) or the older poll_task(endpoint, task_id) (the endpoint is no longer needed)."""
    tid = task_id or endpoint_or_id
    start = time.time()
    while True:
        result = get_task(tid)
        status = result.get("status", "UNKNOWN")
        progress = result.get("progress") or 0
        print(f"  [{status}] {progress}%")

        if status == "SUCCEEDED":
            return result
        if status in ("FAILED", "CANCELED"):
            err = (result.get("task_error") or {}).get("message") or "Unknown error"
            print(f"Task {status}: {err}", file=sys.stderr)
            sys.exit(1)
        if time.time() - start > timeout:
            print(f"Timeout after {timeout}s", file=sys.stderr)
            sys.exit(1)

        time.sleep(interval)


def download_model(url: str, output_path: str):
    r = requests.get(url, stream=True, timeout=300)
    r.raise_for_status()
    Path(output_path).parent.mkdir(parents=True, exist_ok=True)
    with open(output_path, "wb") as f:
        for chunk in r.iter_content(8192):
            f.write(chunk)
    size_mb = os.path.getsize(output_path) / (1024 * 1024)
    print(f"  Downloaded: {output_path} ({size_mb:.1f} MB)")


def download_task_models(task: dict, output_dir: str, name_prefix: str, formats: list = None):
    if formats is None:
        formats = ["glb"]
    task = normalize(task)
    model_urls = task.get("model_urls") or {}
    for fmt in formats:
        url = model_urls.get(fmt)
        if url:
            out = os.path.join(output_dir, f"{name_prefix}.{fmt}")
            download_model(url, out)

    # Download textures if available (v2: maps that were not produced are null)
    texture_urls = task.get("texture_urls") or []
    for i, tex in enumerate(texture_urls):
        for tex_type, tex_url in tex.items():
            if tex_url:
                out = os.path.join(output_dir, f"{name_prefix}_tex{i}_{tex_type}.png")
                download_model(tex_url, out)
