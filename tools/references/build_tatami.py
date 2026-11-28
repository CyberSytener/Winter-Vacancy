"""Build a local, clickable study of the tatami room from the installed RU 1.08 files."""
import argparse
import base64
import hashlib
import io
import json
from pathlib import Path

from PIL import Image


def decode_reference_png(raw, key):
    header = bytes(x ^ y for x, y in zip(raw[16:32], key))
    with Image.open(io.BytesIO(header + raw[32:])) as image:
        return image.convert("RGBA")


def build(source, library):
    root = source / "www"
    section = library / "09-tatami-click"
    section.mkdir(parents=True, exist_ok=True)
    manifest_file = library / "manifest.json"
    manifest = json.loads(manifest_file.read_text("utf-8-sig")) if manifest_file.exists() else {"images": []}
    key = bytes.fromhex(json.loads((root / "data/System.json").read_text("utf-8-sig"))["encryptionKey"])
    records = {entry["local"]: entry for entry in manifest["images"]}

    def extract(stem, name):
        original = root / "img/pictures" / (stem + ".rpgmvp")
        raw = original.read_bytes()
        image = decode_reference_png(raw, key)
        target = section / (name + ".png")
        image.save(target)
        local = target.relative_to(library).as_posix()
        records[local] = dict(source=original.relative_to(root).as_posix(), local=local,
                              size=image.size, visible_bounds=image.getbbox(),
                              sha256=hashlib.sha256(target.read_bytes()).hexdigest(),
                              source_sha256=hashlib.sha256(raw).hexdigest())
        return image

    room = extract("S_JapaneseStyleRoom_0000", "room")
    table = extract("TESaccessories_JapanesestyleTable", "table")
    positions = {}
    masks = {}
    for place in ["LowerLeft", "UpperLeft", "UpperRight"]:
        for phase in range(2):
            name = f"{place}-{phase}"
            image = extract(f"MAP1/D_1_JapaneseStyleRoom_{place}Tall1_{phase:04}", name)
            positions[name] = image.getbbox()
            alpha = image.getchannel("A").crop(positions[name])
            masks[name] = base64.b64encode(alpha.tobytes()).decode("ascii")
    sample = Image.new("RGBA", (745, 400), "#b8c9d1")
    sample.alpha_composite(room)
    sample.alpha_composite(table, (291, 219))
    sample.alpha_composite(Image.open(section / "LowerLeft-0.png"))
    sample.convert("RGB").save(section / "preview.png")
    manifest.update(version="RU 1.08", source=str(root.resolve()), images=list(records.values()))
    manifest_file.write_text(json.dumps(manifest, ensure_ascii=False, indent=2), "utf8")
    events = json.loads((root / "data/CommonEvents.json").read_text("utf-8-sig"))
    ranges = {123: [2587], 196: [850, 852, 853], 47: [51, 52, 53, 54, 55, 58, 59, 60, 61, 62, 76, 77, 78, 145, 146, 147],
              8: list(range(8, 14)), 9: [17, 18, 19, 20, 21, 22, 26, 28, 32], 76: [166, 168, 169, 170, 172, 173, 219, 220]}
    excerpts = {str(n): {i: events[n]["list"][i] for i in indices} for n, indices in ranges.items()}
    (section / "commands.json").write_text(json.dumps(excerpts, ensure_ascii=False, indent=2), "utf8")
    template = Path(__file__).with_name("tatami.html").read_text("utf-8-sig")
    (section / "index.html").write_text(template.replace("__BOUNDS__", json.dumps(positions)).replace("__MASKS__", json.dumps(masks)), "utf8")
    print(positions)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("library", type=Path)
    args = parser.parse_args()
    build(args.source, args.library)
