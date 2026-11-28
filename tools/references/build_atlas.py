"""Build a local portrait study from a Winter Memories RU 1.08 installation."""
import argparse
import hashlib
import io
import json
from pathlib import Path

from PIL import Image


def build(source, library):
    root = source / "www"
    pictures = root / "img/pictures"
    key = bytes.fromhex(json.loads((root / "data/System.json").read_text("utf-8-sig"))["encryptionKey"])
    section = library / "08-layer-atlas"
    section.mkdir(parents=True, exist_ok=True)
    records = []
    groups = {}

    def extract(group, relative):
        original = pictures / (relative + ".rpgmvp")
        raw = original.read_bytes()
        png = bytes(a ^ b for a, b in zip(raw[16:32], key)) + raw[32:]
        image = Image.open(io.BytesIO(png)).convert("RGBA")
        target = section / group / (original.stem + ".png")
        target.parent.mkdir(exist_ok=True)
        image.save(target)
        record = {
            "source": original.relative_to(root).as_posix(),
            "local": target.relative_to(library).as_posix(),
            "size": image.size,
            "visible_bounds": image.getbbox(),
            "sha256": hashlib.sha256(target.read_bytes()).hexdigest(),
            "source_sha256": hashlib.sha256(raw).hexdigest(),
        }
        records.append(record)
        return target.relative_to(section).as_posix()

    for name in ["Yui", "Rion", "Miyuki", "Akari", "Shizuku"]:
        prefix = f"Tachi_{name}/E_{name}"
        stems = [prefix + "1_StandingHorizon1"] + [prefix + f"_StandingExpression{i}" for i in range(1, 5)]
        groups[name] = [[extract(name, f"{stem}_{i:04d}") for i in range(3)] for stem in stems]
    groups["Boku"] = [[extract("Boku", f"Themaincharacter{variant}_{i:04d}") for i in range(3)]
                      for variant in ["", "2", "3"]]

    template = Path(__file__).with_name("atlas.html").read_text("utf8")
    (section / "index.html").write_text(template.replace("__GROUPS__", json.dumps(groups)), "utf8")
    manifest = library / "manifest.json"
    data = json.loads(manifest.read_text("utf-8-sig")) if manifest.exists() else {"version": "RU 1.08", "images": []}
    data["source"] = str(root.resolve())
    existing = {r["local"]: r for r in data["images"]}
    existing.update({r["local"]: r for r in records})
    data["images"] = list(existing.values())
    manifest.write_text(json.dumps(data, ensure_ascii=False, indent=2), "utf8")
    print(f"{len(records)} verified source images decoded to {section}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="Directory containing Game.exe and www/")
    parser.add_argument("library", type=Path, help="Local reference library outside the game repository")
    args = parser.parse_args()
    build(args.source, args.library)
