"""Render the boiler room on the vestibule's 480 × 270 projection."""

from random import Random

from PIL import Image, ImageDraw

import draw_vestibule as art
from draw_vestibule import box, deck, face, line, point, wall

STONE_EDGE = "#61574e"
RAIL = "#634d41"
IRON = ("#7c8b82", "#56695e", "#42554e")
BRASS = ("#b58251", "#9a664b", "#6f4a3d")


def room():
    rng = Random(31)
    for axis, width, clay, flecks in [
        ("u", 158, "#c5b6a0", ("#ccbda6", "#bcae97", "#beae99")),
        ("v", 146, "#ac9d8d", ("#b4a694", "#a39585", "#a69888")),
    ]:
        wall(axis, 0, width, -2, 101, clay, STONE_EDGE)
        for _ in range(120):
            run = rng.randrange(2, width - 5)
            z = rng.randrange(12, 95)
            wall(axis, run, run + rng.choice((1, 2, 3)), z, z + 1, rng.choice(flecks))
        wall(axis, 0, width, 0, 9, "#8e8173", STONE_EDGE, 1)
        wall(axis, 0, width, 8, 9, "#b4a593", offset=1)
        wall(axis, 0, width, 94, 101, "#70584c", RAIL)
        wall(axis, 0, width, 98, 99, "#9b7e67", offset=1)
        for run in (0, width - 5):
            wall(axis, run, run + 4, -1, 95, "#7e6857", RAIL, 2)
            wall(axis, run + 1, run + 1, 8, 94, "#a08972", offset=2)

    box(100, 132, 145, 159, -11, -5, ("#847768", "#584c44", "#706254"))
    box(0, 0, 158, 146, -10, 0, ("#a49b87", "#6f6255", "#8a7a65"))
    flags = ("#aaa18e", "#b1a895", "#a69e8b", "#b4ab96")
    for u in range(0, 158, 18):
        for v in range(-((u // 18) % 2) * 12, 146, 24):
            deck(u, max(0, v), min(u + 18, 158), min(v + 24, 146), 0,
                 rng.choice(flags), "#938a79")
    line([(157, 0, 1), (157, 146, 1), (0, 146, 1)], "#c2b49b")
    line([(103, 154, -5), (142, 154, -5)], "#a39179")

    # Raised threshold and a rubber mat before the return door.
    wall("u", 105, 151, 1, 81, "#805a45", "#513c32", 1)
    wall("u", 109, 146, 2, 76, "#787367", "#514a41", 2)
    wall("u", 111, 144, 5, 59, "#868175", "#60594c", 3)
    wall("u", 115, 140, 60, 71, "#979990", "#554f47", 3)
    wall("u", 117, 138, 63, 69, "#b1b1a1", offset=3)
    wall("u", 136, 142, 31, 34, "#c2a173", "#6e5c47", 4)
    box(104, 1, 152, 5, 0, 2, ("#938572", "#746652", "#695c4e"))
    deck(111, 9, 145, 30, 1, "#65695d", "#5c5b50")
    for u in range(114, 145, 3):
        line([(u, 11, 1), (u, 28, 1)], "#757569")

    # A high window and a small card rack give the walls distinct scales.
    wall("v", 39, 77, 57, 87, "#776053", RAIL, 2)
    wall("v", 42, 74, 60, 84, "#667987", "#4a5559", 3)
    face([(3, 43, 61), (3, 73, 61), (3, 73, 67), (3, 64, 73),
          (3, 57, 69), (3, 49, 75), (3, 43, 68)], "#8a9aa2")
    wall("v", 56, 59, 60, 84, "#725d50", offset=4)
    box(0, 39, 7, 77, 55, 58, ("#9f8065", "#826855", "#635044"))
    wall("u", 41, 75, 44, 68, "#6d6658", "#56483e", 2)
    wall("u", 45, 58, 48, 65, "#bfad87", offset=3)
    wall("u", 60, 72, 49, 62, "#d2b891", offset=3)
    for z in (52, 56, 59):
        line([(62, 4, z), (69, 4, z)], "#a18c6b")
    box(14, 1, 27, 5, 70, 87, ("#82705d", "#d2b182", "#ae926f"), "#685748")
    wall("u", 16, 25, 72, 85, "#ead0a3", "#836e55", 6)
    for u in (17, 21, 24):
        line([(u, 6, 73), (u, 6, 84)], "#8b795d")


def equipment():
    # Workshop bench, oil tin, and open tray for the spanners.
    deck(42, 10, 101, 36, 1, "#958975")
    for u in (45, 93):
        box(u, 10, u + 4, 31, 0, 26, ("#937259", "#765843", "#634b3d"))
    box(43, 9, 99, 34, 24, 29, ("#a58364", "#8a6b50", "#6e5544"))
    box(50, 14, 68, 30, 29, 34, ("#69766a", "#57675c", "#414f4a"))
    deck(51, 15, 67, 28, 34, "#4b554a")
    line([(54, 20, 35), (64, 20, 35)], "#b9b8a9", 2)
    line([(54, 26, 35), (61, 26, 35)], "#a5a89c", 2)
    box(82, 12, 89, 20, 29, 38, ("#baa577", "#927f5e", "#75664d"))
    box(83, 13, 88, 19, 38, 40, ("#89765b", "#726047", "#604f40"))
    deck(74, 23, 92, 31, 30, "#8c5750", "#754a46")
    line([(76, 25, 30), (89, 25, 30)], "#a7695d")

    # Pipes sit on the right wall before the casing is drawn in front.
    for v, z in ((94, 69), (105, 77)):
        path = [(3, 137, 8), (3, 137, z), (3, v, z), (3, v, 52)]
        line(path, "#58483d", 6)
        line(path, "#a97c54", 4)
        line([(3, 136, 16), (3, 136, z), (3, v + 2, z)], "#bf9467")
        wall("v", v + 9, v + 13, z - 3, z + 3, "#796755", "#614c3e", 4)
    box(2, 124, 11, 134, 33, 44, BRASS)
    line([(11, 128, 38), (19, 128, 38)], "#714e40", 3)

    # Chamfered casing, service panel, and vent on the side.
    deck(12, 87, 53, 137, 1, "#8d8472")
    box(17, 94, 51, 133, 0, 10, ("#696b61", "#5c5b51", "#424942"))
    box(14, 90, 50, 134, 8, 59, IRON, "#39463f")
    box(19, 95, 44, 129, 59, 63, ("#89968a", "#6a7b72", "#52665c"))
    for v, height in ((105, 77), (119, 69)):
        box(25, v - 3, 31, v + 3, 63, 66, BRASS)
        path = [(28, v, 65), (28, v, height), (3, v, height)]
        line(path, "#685144", 4)
        line(path, "#b88559", 2)
    line([(49, 91, 58), (49, 133, 58), (15, 133, 58)], "#a6aa94")
    wall("v", 94, 125, 15, 54, "#677a6e", "#39483f", 51)
    wall("v", 95, 124, 35, 53, "#566557", "#455246", 52)
    wall("v", 96, 123, 17, 32, "#728477", "#47584f", 52)
    for v in (96, 122):
        line([(53, v, 18), (53, v, 19)], "#b1b3a1")
    for u in range(19, 47, 4):
        wall("u", u, u + 1, 23, 40, "#394c45", offset=135)
        wall("u", u + 1, u + 2, 23, 40, "#60736b", offset=135)
    line([(51, 98, 13), (51, 130, 13)], "#4a5b50")
    # Small drain cover and a wire-basket holding folded maintenance cloths.
    deck(83, 107, 99, 123, 1, "#78766b", "#69695b")
    for v in range(109, 123, 3):
        line([(85, v, 1), (97, v, 1)], "#989385")
    box(25, 133, 34, 142, 0, 7, ("#a28870", "#8e7561", "#705f52"))
    box(25, 133, 34, 142, 7, 9, ("#b69e7e", "#a5896b", "#7e6d57"))


if __name__ == "__main__":
    for name, paint in [("boiler-shell", room), ("boiler-fixtures", equipment)]:
        layer = Image.new("RGBA", art.SIZE)
        art.draw = ImageDraw.Draw(layer)
        paint()
        layer.save(art.OUTPUT / f"{name}.png", optimize=True)
