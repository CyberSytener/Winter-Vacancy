"""Measure the portrait sample already assembled by build_atlas.py (RU 1.08)."""
import argparse
from collections import defaultdict
import hashlib
import json
from pathlib import Path, PurePosixPath

from PIL import Image


def measure(library):
    manifest = json.loads((library / "manifest.json").read_text("utf-8-sig"))
    if manifest["version"] != "RU 1.08":
        raise ValueError("Expected the RU 1.08 atlas")

    series = defaultdict(dict)
    for entry in manifest["images"]:
        path = PurePosixPath(entry["local"])
        if len(path.parts) != 3 or path.parts[0] != "08-layer-atlas":
            continue
        stem, phase = path.stem.rsplit("_", 1)
        frames = series[path.parent.name, stem]
        phase = int(phase)
        if phase in frames:
            raise ValueError(f"Duplicate phase: {path}")
        frames[phase] = path
    if not series:
        raise ValueError("Build 08-layer-atlas first")

    rows = defaultdict(dict)
    pixel_digests = set()
    for (name, stem), frames in sorted(series.items()):
        if sorted(frames) != [0, 1, 2]:
            raise ValueError(f"Incomplete series: {name}/{stem}")
        role = "full" if name == "Boku" else "face" if "Expression" in stem else "body"
        counts = rows[name].setdefault(role, {"series": 0, "frames": 0})
        counts["series"] += 1
        counts["frames"] += len(frames)
        for path in frames.values():
            with Image.open(library / path) as image:
                rgba = image.convert("RGBA")
            pixel_digests.add((rgba.size, hashlib.sha256(rgba.tobytes()).hexdigest()))
            if role == "face":
                alpha = rgba.getchannel("A").histogram()
                coverage = round(100 * (sum(alpha) - alpha[0]) / sum(alpha), 3)
                covered = counts.setdefault("alpha_pct", [coverage, coverage])
                covered[0] = min(covered[0], coverage)
                covered[1] = max(covered[1], coverage)

    for name, roles in rows.items():
        if "full" in roles:
            continue
        if roles.get("body", {}).get("series") != 1 or "face" not in roles:
            raise ValueError(f"Expected one body series and expression layers: {name}")
        roles["phase_matched_combinations"] = roles["face"]["frames"]
    return {"sample": dict(rows), "distinct_size_and_rgba": len(pixel_digests)}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("library", type=Path)
    args = parser.parse_args()
    print(json.dumps(measure(args.library), indent=2))
