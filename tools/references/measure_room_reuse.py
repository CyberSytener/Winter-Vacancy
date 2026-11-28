"""Measure the genkan and tatami room sample in Winter Memories RU 1.08."""
import argparse
from collections import defaultdict
from functools import reduce
import hashlib
import json
from pathlib import Path
import re

from PIL import Image, ImageChops, ImageOps

from build_tatami import decode_reference_png


def picture(cmd):
    if cmd["code"] != 231 or not cmd["parameters"][1]:
        raise ValueError("Expected Show Picture with an asset name")
    return "pictures/" + cmd["parameters"][1]


def series(stem, count, digits=4):
    return [f"{stem}{index:0{digits}}" for index in range(count)]


def fingerprint(image):
    return image.size, hashlib.sha256(image.tobytes()).hexdigest()


def measure(www):
    def data(file):
        return json.loads((www / "data" / file).read_text("utf-8-sig"))

    scene = data("Map010.json")
    events = data("CommonEvents.json")
    key = bytes.fromhex(data("System.json")["encryptionKey"])
    mapping = www / "img/pictures/MAP1"
    figure_names = {p.stem.casefold(): p.stem for p in mapping.glob("*.rpgmvp")}

    def read(name):
        raw = (www / "img" / (name + ".rpgmvp")).read_bytes()
        image = decode_reference_png(raw, key)
        normalized = Image.new("RGBA", image.size)
        normalized.alpha_composite(image)
        return normalized

    def ce(number, index):
        return events[number]["list"][index]

    def page_event(number, index):
        return scene["events"][number]["pages"][0]["list"][index]

    clock_line = next(line for line in (www / "js/plugins.js").read_text("utf-8-sig").splitlines()
                      if '"name":"Chronus"' in line)
    clock = json.loads(clock_line.rstrip(","))["parameters"]
    fog = re.search(r":([^,<>]+),", scene["note"])[1]
    shared = {"parallaxes/" + scene["parallaxName"], "fogs/" + fog}
    shared.update("pictures/" + file for file in clock.values() if re.fullmatch(r"clock_\d+", file))
    shared.update(picture(ce(5, index)) for index in (13, 14, 21, 22, 80))
    shared.add(picture(page_event(29, 139)))
    shared.update(series(picture(ce(89, 15)).removesuffix("0000"), 3))
    for name in shared:
        if not (www / "img" / (name + ".rpgmvp")).is_file():
            raise FileNotFoundError(name)

    rooms = {}
    full, unmirrored, mirrored = set(), defaultdict(list), defaultdict(list)
    samples = (
        ("genkan", [3192, 3181, 3169, 3139], [1562, 1557, 1551, 1545], [1173, 1174],
         [67, 70, 73], 39, [57, 80, 103, 126]),
        ("tatami", [2587, 2576, 2564, 2534], [1306, 1301, 1295, 1289], [852],
         [], 47, [53, 76, 99, 122, 145, 168]),
    )
    for name, stills, transitions, furniture, arrows, event, figures in samples:
        shells = [picture(ce(123, index)) for index in stills]
        if shells != [picture(ce(124, index)) for index in transitions]:
            raise ValueError(f"Different static and transition asset sets: {name}")
        room = read(shells[0])
        variants = {}
        for variant in shells[1:]:
            difference = ImageChops.difference(room, read(variant))
            changed = reduce(ImageChops.lighter, difference.split())
            variants[variant] = {"pixels": room.width * room.height - changed.histogram()[0],
                                 "bounds": changed.getbbox()}
        local = {shells[0]}
        for asset in [picture(ce(196, i)) for i in furniture] + [picture(ce(4, i)) for i in arrows]:
            if not (www / "img" / (asset + ".rpgmvp")).is_file():
                raise FileNotFoundError(asset)
            local.add(asset)
        placements = {}
        missing = []
        case_differences = []
        for index in figures:
            start, template, args = (ce(event, i)["parameters"][0] for i in range(index, index + 3))
            slot = re.fullmatch(r"this\.PlayRenAnime\((\d+),", start)[1]
            concrete = re.sub(r'"\s*\+\s*\$gameVariables\.value\(\d+\)\s*\+\s*"', "1", template)
            stem = re.fullmatch(r'"pictures/MAP1/(.+_)0000"\s*,', concrete)[1]
            count, ticks, order = map(int, args.split(",")[:3])
            if (count, ticks, order) != (2, 50, 2):
                raise ValueError(f"Unexpected animation at CE {event}[{index}]")
            for requested in series(stem, count):
                actual = figure_names.get(requested.casefold())
                if actual is None:
                    missing.append(requested)
                    continue
                if actual != requested:
                    case_differences.append([requested, actual])
                file = "pictures/MAP1/" + actual
                local.add(file)
                image = read(file)
                bounds = image.getbbox()
                if bounds is None:
                    raise ValueError(f"Empty figure: {file}")
                placements[actual] = {"slot": int(slot), "bounds": bounds}
                full.add(fingerprint(image))
                cropped = image.crop(bounds)
                direct = fingerprint(cropped)
                unmirrored[direct].append(actual)
                mirrored[min(direct, fingerprint(ImageOps.mirror(cropped)))].append(actual)
        rooms[name] = {"local_paths": sorted(local), "variants": variants,
                       "figures": placements, "missing": missing, "case_differences": case_differences,
                       "total_with_shared": len(local | shared)}

    paths = {path for room in rooms.values() for path in room["local_paths"]}
    return {"shared": sorted(shared), "rooms": rooms, "total_paths": len(paths | shared),
            "distinct_full_figures": len(full), "cropped_groups": list(unmirrored.values()),
            "cropped_groups_with_mirroring": list(mirrored.values())}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("www", type=Path, help="www folder in the local RU 1.08 installation")
    args = parser.parse_args()
    print(json.dumps(measure(args.www), indent=2))
