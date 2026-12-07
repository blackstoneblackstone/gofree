#!/usr/bin/env python3
"""
Generate gofree '歇一下' (RestReminder) character reference portrait + 21 per-step 3s 360p video clips
using Google Gemini API (gemini-nano-banana-2.1 + gemini-omni-1.2-flash via Interactions API).

Usage:
  python3 tools/generate_rest_videos.py --ref-only
  python3 tools/generate_rest_videos.py
"""

import argparse
import base64
from concurrent.futures import ThreadPoolExecutor, as_completed
import json
import os
import sys
import threading
import time
import urllib.error
import urllib.request

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(line_buffering=True)

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.dirname(SCRIPT_DIR)
OUTPUT_DIR = os.path.join(PROJECT_ROOT, "Resources", "RestVideos")
REF_IMAGE_PATH = os.path.join(PROJECT_ROOT, "design", "rest-character-ref.jpg")

INTERACTIONS_URL = "https://generativelanguage.googleapis.com/v1beta/interactions"
IMAGE_MODEL = "gemini-nano-banana-2.1"
VIDEO_MODEL = "gemini-omni-1.2-flash"

CHARACTER_PORTRAIT_PROMPT = (
    "Photorealistic cinematic medium-close portrait of a stunningly beautiful 21-year-old "
    "sweet Chinese young woman with actress-level doll-like visuals: huge, ultra-bright sparkling "
    "round almond-doe eyes, long natural curled eyelashes, plump charming aegyo-sal, a radiant "
    "sweet crescent smile, and signature deep adorable pear-blossom dimples on both cheeks. "
    "Petite delicate heart-shaped baby face, flawless luminous porcelain-fair dewy skin with a "
    "soft rosy glow, wispy airy bangs with silky dark-chestnut shoulder-length softly layered hair. "
    "Wearing a cozy chic cream-white ribbed knit cardigan over a soft blush camisole and dainty "
    "pearl stud earrings. Sitting in a sunlit modern minimalist office with soft golden morning "
    "window light, creamy bokeh background, 85mm f/1.4 portrait lens, high-key fresh editorial beauty."
)

ROLE_PREFIX = (
    "Use the reference image as the character and outfit reference (keep the exact same sweet "
    "23-year-old Chinese young woman with large round doe eyes, wispy air bangs, deep cheek dimples, "
    "chestnut wavy shoulder-length hair, and cream-white knit cardigan; adapt the setting naturally "
    "to the scene below rather than using the image as a literal starting frame). "
    "Single unbroken continuous cinematic shot, smooth natural motion: "
)

ROLE_SUFFIX = " Gentle natural ambient sound only, no dialogue, no vocals, no text or watermarks."

# 7 core activities x 3 steps = 21 clips (afternoon-emergency reuses restroom-no-phone steps 1..3)
STEP_JOBS = [
    # 1. chin-rest
    ("chin-rest-step1", "At a sunlit wooden office desk with an open laptop, she gently rests her chin on one hand and gazes calmly at a blank document on the screen in a thoughtful pose."),
    ("chin-rest-step2", "Medium close-up at her sunlit office desk: resting her elbow lightly on the desk, she gently massages her inner brow and temple in slow soothing circles with her fingertips to relieve eye strain."),
    ("chin-rest-step3", "At her sunlit wooden desk, she lightly supports her forehead with one hand, relaxes her jaw and shoulders completely, and blinks slowly with a peaceful unfocused gaze as tension melts away."),
    # 2. under-desk-stretch
    ("under-desk-stretch-step1", "Side three-quarter view at a modern wooden office desk showing her calm upright posture while under the desk she slowly flexes her ankles, pulling her toes up and pointing her feet smoothly."),
    ("under-desk-stretch-step2", "Seated calmly at her sunlit office desk in a side medium shot, she subtly tenses her legs under the desk for a moment and then exhales softly as her posture relaxes comfortably."),
    ("under-desk-stretch-step3", "Seated comfortably at her wooden office desk with both feet resting flat on the floor, warm sunlight on her face, smiling gently with sweet cheek dimples as her legs feel light and relaxed."),
    # 3. ambient-noise
    ("ambient-noise-step1", "At her modern sunlit office desk, she lifts sleek cream-white over-ear noise-canceling headphones with both hands and places them gently over her ears, blocking out office noise."),
    ("ambient-noise-step2", "Wearing sleek cream-white over-ear headphones at her desk, she turns her gaze away from the laptop screen toward soft sunlit greenery outside the window in calm serenity."),
    ("ambient-noise-step3", "Wearing cream-white over-ear headphones in warm window light, she softly closes her eyes and takes a slow, peaceful deep breath, shoulders relaxing with a faint sweet dimpled smile."),
    # 4. low-energy-camouflage
    ("low-energy-camouflage-step1", "Sitting at her sunlit wooden desk, she calmly clicks her wireless mouse to minimize a busy work window and leans back slightly with a relieved exhale."),
    ("low-energy-camouflage-step2", "At her tidy wooden office desk, she leisurely doodles a cute little star on a paper notepad with a pen and straightens a folder, hands moving lightly while her mind rests."),
    ("low-energy-camouflage-step3", "Setting her pen down neatly on the notepad at her desk, she looks refreshed and relaxed with bright round doe eyes and sweet cheek dimples."),
    # 5. restroom-no-phone (also used for afternoon-emergency)
    ("restroom-no-phone-step1", "At her wooden office desk, she deliberately places her smartphone face-down on the desk, leaves it behind, and stands up lightly with a relaxed expression."),
    ("restroom-no-phone-step2", "Standing in a clean, bright, minimalist modern washroom vanity area with warm hotel-like lighting, she closes her eyes peacefully and takes a slow, calming deep breath."),
    ("restroom-no-phone-step3", "At a clean minimalist white porcelain sink in warm lighting, she lets cool clear tap water flow gently over her inner wrists, then looks up refreshed with bright clear eyes."),
    # 6. slow-water-refill
    ("slow-water-refill-step1", "Holding a clean white ceramic mug, she walks slowly and unhurriedly along a bright sunlit modern office hallway lined with green indoor plants toward the pantry."),
    ("slow-water-refill-step2", "In a bright sunlit office pantry while water fills her white ceramic mug at a dispenser, she gazes peacefully out a large window at distant greenery and drops her shoulders in a slow breath."),
    ("slow-water-refill-step3", "Back at her sunlit wooden office desk holding her warm white ceramic mug, she takes a gentle unhurried sip of water and smiles sweetly with deep cheek dimples."),
    # 7. stairwell-or-downstairs
    ("stairwell-or-downstairs-step1", "Holding a small kraft paper parcel envelope, she steps lightly out of glass office doors into a quiet, bright sunlit modern stairwell landing, enjoying the change of space."),
    ("stairwell-or-downstairs-step2", "Outdoors on a sunny green office courtyard terrace with a gentle breeze moving her wispy bangs and wavy hair, she raises both arms overhead in a big, joyful stretch in warm sunlight."),
    ("stairwell-or-downstairs-step3", "Walking leisurely back into the bright modern office workspace after fresh air, she takes a light breath with relaxed shoulders and a sweet radiant dimpled smile."),
    # 8. Lunch Nap NSDR (4 stages)
    ("nsdr-stage1", "In a quiet, warm sunlit lounge corner of a modern office with soft sheer curtains, she reclines comfortably back into a plush ergonomic lounge chair, gently placing sleek cream-white over-ear headphones over her ears and softly closing her eyes."),
    ("nsdr-stage2", "Reclining comfortably in an ergonomic lounge chair wearing cream-white over-ear headphones in soft golden midday light, her eyes are peacefully closed, brow and jaw relaxed, taking a slow soothing deep breath as her shoulders gently sink."),
    ("nsdr-stage3", "Serene medium shot of her resting deeply reclined in a cozy armchair with a soft cream knit throw blanket over her lap, wearing cream-white over-ear headphones, eyes gently closed in tranquil Yoga Nidra stillness under warm filtered light."),
    ("nsdr-stage4", "Waking gently and refreshed from her midday rest in warm sunlight, resting her cream-white headphones around her neck, she opens her sparkling round doe eyes without grogginess, stretches her shoulders lightly, and smiles sweetly with deep cheek dimples."),
]


def post_interaction(api_key: str, payload: dict, timeout: int = 600) -> dict:
    req = urllib.request.Request(
        url=INTERACTIONS_URL,
        data=json.dumps(payload).encode("utf-8"),
        headers={
            "Content-Type": "application/json",
            "x-goog-api-key": api_key,
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return json.loads(resp.read().decode("utf-8"))


def generate_reference_image(api_key: str, force: bool = False) -> None:
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    os.makedirs(os.path.dirname(REF_IMAGE_PATH), exist_ok=True)
    if os.path.exists(REF_IMAGE_PATH) and not force:
        print(f"[ref] Existing reference portrait found: {REF_IMAGE_PATH}")
        return

    print(f"[ref] Generating character reference portrait with {IMAGE_MODEL}...")
    payload = {
        "model": IMAGE_MODEL,
        "input": CHARACTER_PORTRAIT_PROMPT,
        "response_format": {
            "type": "image",
            "aspect_ratio": "16:9",
            "image_size": "1K",
            "mime_type": "image/jpeg",
        },
    }
    res = post_interaction(api_key, payload, timeout=180)
    for step in res.get("steps", []):
        if step.get("type") == "model_output":
            for part in step.get("content", []):
                if part.get("type") == "image" and part.get("data"):
                    raw = base64.b64decode(part["data"])
                    with open(REF_IMAGE_PATH, "wb") as f:
                        f.write(raw)
                    usage = res.get("usage", {})
                    print(f"[ref] Saved {REF_IMAGE_PATH} ({len(raw) / 1024:.1f} KB), tokens={usage.get('total_tokens')}")
                    return
    raise RuntimeError(f"No image returned: {json.dumps(res)[:400]}")


class RateLimiter:
    """Spaces out API requests to stay safely within Tier 1 (8 RPM) limits."""

    def __init__(self, min_interval_sec: float = 8.5):
        self.min_interval_sec = min_interval_sec
        self.lock = threading.Lock()
        self.next_allowed = 0.0

    def wait(self):
        with self.lock:
            now = time.monotonic()
            wait_s = max(0.0, self.next_allowed - now)
            self.next_allowed = max(now, self.next_allowed) + self.min_interval_sec
        if wait_s > 0:
            time.sleep(wait_s)


def generate_single_clip(
    api_key: str,
    ref_b64: str,
    clip_id: str,
    scene_desc: str,
    limiter: RateLimiter,
    force: bool = False,
) -> dict:
    out_path = os.path.join(OUTPUT_DIR, f"{clip_id}.mp4")
    if os.path.exists(out_path) and os.path.getsize(out_path) > 10_000 and not force:
        print(f"[skip] {clip_id}.mp4 already exists ({os.path.getsize(out_path) / 1024:.0f} KB)")
        return {"clip_id": clip_id, "skipped": True, "usage": {}}

    full_prompt = f"{ROLE_PREFIX}{scene_desc}{ROLE_SUFFIX}"
    payload = {
        "model": VIDEO_MODEL,
        "input": [
            {"type": "image", "data": ref_b64, "mime_type": "image/jpeg"},
            {"type": "text", "text": full_prompt},
        ],
        "response_format": {
            "type": "video",
            "duration": "3s",
            "aspect_ratio": "16:9",
            "resolution": "360p",
        },
    }

    for attempt in range(1, 5):
        limiter.wait()
        print(f"[start] {clip_id} (attempt {attempt})...")
        try:
            res = post_interaction(api_key, payload, timeout=600)
            video_b64 = None
            video_uri = None
            for step in res.get("steps", []):
                if step.get("type") == "model_output":
                    for part in step.get("content", []):
                        if part.get("type") == "video":
                            video_b64 = part.get("data")
                            video_uri = part.get("uri")

            if video_b64:
                raw = base64.b64decode(video_b64)
            elif video_uri:
                dl_req = urllib.request.Request(video_uri, headers={"x-goog-api-key": api_key})
                with urllib.request.urlopen(dl_req, timeout=300) as dl_resp:
                    raw = dl_resp.read()
            else:
                raise RuntimeError(f"Empty video output for {clip_id}: {json.dumps(res)[:300]}")

            with open(out_path, "wb") as f:
                f.write(raw)
            usage = res.get("usage", {})
            print(
                f"[done]  {clip_id}.mp4 ({len(raw) / 1024:.0f} KB) | "
                f"in={usage.get('total_input_tokens', 0)} "
                f"thought={usage.get('total_thought_tokens', 0)} "
                f"out={usage.get('total_output_tokens', 0)}"
            )
            return {"clip_id": clip_id, "skipped": False, "usage": usage}

        except urllib.error.HTTPError as e:
            body = e.read().decode("utf-8", errors="replace")
            if e.code in (429, 500, 502, 503, 504) and attempt < 4:
                backoff = 22 * attempt
                print(f"[retry] {clip_id} HTTP {e.code}, sleeping {backoff}s...")
                time.sleep(backoff)
                continue
            raise RuntimeError(f"{clip_id} failed HTTP {e.code}: {body[:300]}")
        except Exception as e:
            if attempt < 4:
                backoff = 15 * attempt
                print(f"[retry] {clip_id} error ({e}), sleeping {backoff}s...")
                time.sleep(backoff)
                continue
            raise


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--ref-only", action="store_true", help="Only generate character-ref.jpg")
    parser.add_argument("--force-ref", action="store_true", help="Regenerate character-ref.jpg")
    parser.add_argument("--force", action="store_true", help="Regenerate existing mp4 clips")
    parser.add_argument("--workers", type=int, default=3, help="Concurrent workers (default: 3)")
    parser.add_argument("--only", type=str, default="", help="Comma-separated clip IDs to run")
    args = parser.parse_args()

    api_key = os.environ.get("GEMINI_API_KEY")
    if not api_key:
        print("Error: GEMINI_API_KEY is not set.", file=sys.stderr)
        sys.exit(1)

    generate_reference_image(api_key, force=args.force_ref)
    if args.ref_only:
        return

    with open(REF_IMAGE_PATH, "rb") as rf:
        ref_b64 = base64.b64encode(rf.read()).decode("ascii")

    only_set = {x.strip() for x in args.only.split(",") if x.strip()}
    jobs = [j for j in STEP_JOBS if not only_set or j[0] in only_set]

    limiter = RateLimiter(min_interval_sec=8.5)
    total_in = 0
    total_thought = 0
    total_out = 0
    failures = []

    print(f"\nGenerating {len(jobs)} step clips (3s, 360p, 16:9) with {args.workers} workers...")
    with ThreadPoolExecutor(max_workers=args.workers) as pool:
        futs = {
            pool.submit(generate_single_clip, api_key, ref_b64, cid, desc, limiter, args.force): cid
            for cid, desc in jobs
        }
        for fut in as_completed(futs):
            cid = futs[fut]
            try:
                res = fut.result()
                u = res.get("usage", {})
                total_in += u.get("total_input_tokens", 0)
                total_thought += u.get("total_thought_tokens", 0)
                total_out += u.get("total_output_tokens", 0)
            except Exception as exc:
                print(f"[FAIL] {cid}: {exc}", file=sys.stderr)
                failures.append((cid, str(exc)))

    cost_usd = (total_in * 1.50 + total_thought * 9.00 + total_out * 12.00) / 1_000_000
    print(
        f"\n=== Summary ===\n"
        f"Succeeded: {len(jobs) - len(failures)}/{len(jobs)}\n"
        f"Tokens: input={total_in}, thought={total_thought}, video_out={total_out}\n"
        f"Estimated video batch cost: ${cost_usd:.3f} USD"
    )
    if failures:
        sys.exit(1)


if __name__ == "__main__":
    main()
