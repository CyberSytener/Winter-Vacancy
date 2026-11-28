"""Render the original vestibule art at its 480 × 270 pixel grid (Pillow)."""

from pathlib import Path
from random import Random

from PIL import Image, ImageDraw

SIZE = (480, 270)
OUTPUT = Path(__file__).resolve().parents[1] / "game/assets/lobby"
INK = "#44312d"
EDGE = "#654333"
WOOD = ("#b38261", "#97664e", "#764b3c")
random = Random(20)
shell = Image.new("RGBA", SIZE)
fixtures = Image.new("RGBA", SIZE)
draw = ImageDraw.Draw(shell)


def point(u, v, z=0):
    return round(246 - u + v), round(96 + (u + v) / 2 - z)


def face(vertices, color, outline=None):
    draw.polygon([point(*vertex) for vertex in vertices], color, outline)


def line(vertices, color, width=1):
    draw.line([point(*vertex) for vertex in vertices], color, width)


def deck(u0, v0, u1, v1, z, color, outline=None):
    face([(u0, v0, z), (u1, v0, z), (u1, v1, z), (u0, v1, z)], color, outline)


def wall(axis, start, end, bottom, top, color, outline=None, offset=0):
    if axis == "u":
        vertices = [(start, offset, bottom), (end, offset, bottom),
                    (end, offset, top), (start, offset, top)]
    else:
        vertices = [(offset, start, bottom), (offset, end, bottom),
                    (offset, end, top), (offset, start, top)]
    face(vertices, color, outline)


def box(u0, v0, u1, v1, bottom, top, colors=WOOD, outline=INK):
    cap, left, right = colors
    wall("u", u0, u1, bottom, top, left, outline, v1)
    wall("v", v0, v1, bottom, top, right, outline, u1)
    deck(u0, v0, u1, v1, top, cap, outline)


def wall_sections():
    wall("u", 0, 177, -4, 103, "#e7c9a8", INK)
    wall("v", 0, 153, -4, 103, "#d3b092", INK)
    # Uneven plaster in the recessed bays, with quiet, bounded flecks.
    for axis, width, shades in [
        ("u", 177, ("#eed2b2", "#dfbd9e", "#e4c4a5")),
        ("v", 153, ("#d9b597", "#cba687", "#d6b496")),
    ]:
        for _ in range(220):
            x = random.randrange(6, width - 8)
            z = random.randrange(7, 100)
            wall(axis, x, x + random.choice((1, 2, 4)), z, z + 1, random.choice(shades))
        wall(axis, 0, width, -2, 5, "#7e5340", EDGE)
        wall(axis, 0, width, 4, 5, "#bc8d66")
        wall(axis, 0, width, 96, 103, "#775042", INK)
        wall(axis, 0, width, 100, 102, "#9a6b51")
    for axis, x, offset in [("u", 0, 2), ("u", 99, 1), ("u", 174, 1),
                             ("v", 0, 1), ("v", 58, 1), ("v", 149, 1)]:
        wall(axis, x, x + 4, -2, 101, "#845843", INK, offset)
        wall(axis, x + 1, x + 1, 0, 99, "#aa7b59", offset=offset)


def floor_sections():
    # The lip of the tiled entry is four pixels below the raised wood.
    box(0, 0, 177, 153, -8, -4, ("#a29c93", "#4a423f", "#65544b"))
    box(111, 144, 156, 167, -8, 0, ("#91624b", "#604236", "#79513e"))
    box(0, 0, 111, 153, -7, 0, ("#b08461", "#604236", "#79513e"))
    box(111, 56, 177, 153, -7, 0, ("#b08461", "#604236", "#79513e"))
    tiles = ("#8e9899", "#9fa4a1", "#a9aba4", "#989e9e")
    for u in range(111, 177, 11):
        for v in range(0, 56, 8):
            deck(u, v, min(u + 11, 177), min(v + 8, 56), -4, random.choice(tiles), "#636d70")
    planks = ("#c09a72", "#b68d67", "#bd936e", "#b9926a", "#c29b75")
    for v in range(0, 153, 8):
        limit = 111 if v < 56 else 177
        for u in range(-((v // 8) % 3) * 9, limit, 29):
            a, b = max(0, u), min(u + 29, limit)
            deck(a, v, b, min(v + 8, 153), 0, random.choice(planks), "#a67c5e")
            if b - a > 10:
                grain = random.randrange(a + 1, b - 6)
                line([(grain, v + 3, 0), (min(grain + 7, b), v + 3, 0)], "#c8a17b")
    for u in (117, 133, 149):
        line([(u, 153, 0), (u, 167, 0)], "#744e3c")
    line([(111, 0, 1), (111, 56, 1), (177, 56, 1)], "#e0ae79", 2)
    line([(111, 0, -1), (111, 56, -1), (177, 56, -1)], "#705044")
    # Step and the narrow receiving mat in the path of the entrance.
    deck(130, 5, 162, 21, -3, "#505652", "#464843")
    line([(131, 7, -3), (161, 7, -3)], "#717972")
    for u in range(133, 161, 4):
        line([(u, 8, -3), (u, 18, -3)], "#5f6963")
    deck(90, 58, 150, 82, 1, "#7c654f", "#735440")
    deck(92, 60, 148, 80, 1, "#a06c53", "#c0926e")
    for u in range(96, 147, 9):
        line([(u, 62, 1), (u + 3, 65, 1), (u, 68, 1), (u - 3, 65, 1), (u, 62, 1)], "#b98765")


def openings():
    wall("u", 111, 166, -4, 82, "#955e45", INK, 1)
    wall("u", 114, 163, -2, 78, "#3e3938", INK, 2)
    for a, b in [(117, 138), (140, 160)]:
        wall("u", a, b, 9, 73, "#809094", "#403d3a", 3)
        wall("u", a + 2, b - 2, 29, 69, "#a9afab", offset=3)
        wall("u", a + 3, b - 3, 48, 66, "#c0c1b5", offset=3)
        wall("u", a, b, -2, 10, "#624b3f", INK, 3)
        for u in range(a + 3, b, 5):
            wall("u", u, u + 1, 10, 74, "#493c37", offset=4)
        for z in (34, 58, 71):
            wall("u", a, b, z, z + 2, "#615044", offset=4)
    wall("u", 136, 138, 21, 34, "#c6a577", INK, 5)
    wall("v", 66, 141, 40, 82, "#8e624c", INK, 1)
    wall("v", 70, 137, 43, 78, "#526670", INK, 2)
    for v in range(72, 137, 22):
        wall("v", v, v + 20, 45, 75, "#a4abb4", offset=3)
        face([(3, v, 45), (3, v + 20, 45), (3, v + 20, 53), (3, v + 13, 58),
              (3, v + 8, 55), (3, v, 58)], "#77828a")
        face([(3, v, 46), (3, v + 20, 46), (3, v + 20, 49), (3, v + 11, 49),
              (3, v + 7, 51), (3, v, 49)], "#c4c1bc")
    for v in (92, 114):
        wall("v", v, v + 2, 43, 78, "#614737", offset=4)
    wall("v", 70, 137, 63, 65, "#74533f", offset=4)
    box(0, 65, 9, 142, 38, 41, ("#ac7d59", "#886047", "#654534"))
    # A little fabric wall hanging in the entrance bay.
    wall("u", 47, 69, 39, 74, "#86654e", INK, 2)
    wall("u", 49, 67, 42, 70, "#c6a788", offset=3)
    wall("u", 51, 65, 45, 66, "#e5c9a6", offset=3)
    face([(52, 3, 48), (58, 3, 59), (64, 3, 48)], "#78877e")
    face([(55, 3, 54), (58, 3, 59), (61, 3, 54)], "#fff0d5")
    wall("u", 44, 72, 72, 74, "#5f4436", offset=4)


def furnishings():
    # Counter, base first, then the visible front, trim, and working surface.
    deck(34, 25, 103, 54, 1, "#9b7659")
    box(38, 25, 98, 48, 0, 36, ("#a77656", "#7d5140", "#634435"))
    wall("u", 42, 94, 5, 32, "#96664a", EDGE, 49)
    for u in range(44, 94, 6):
        wall("u", u, u + 1, 7, 30, "#b2815b", offset=49)
        wall("u", u + 1, u + 1, 7, 30, "#8b5d46", offset=49)
    box(36, 23, 100, 50, 35, 38, ("#c59c73", "#a47150", "#76513a"))
    line([(37, 49, 38), (99, 49, 38)], "#ddba91")
    box(53, 31, 66, 43, 38, 39, ("#576864", "#46574f", "#34463f"))
    deck(54, 32, 65, 42, 39, "#e5d1ac")
    line([(56, 37, 40), (63, 37, 40)], "#aa986e")
    line([(57, 40, 40), (63, 40, 40)], "#b3a078")
    cx, cy = point(87, 32, 39)
    draw.ellipse((cx - 6, cy - 2, cx + 6, cy + 2), "#6e4f36")
    draw.ellipse((cx - 4, cy - 7, cx + 4, cy), "#c28e4d", "#85603a")
    draw.point((cx, cy - 6), "#ffe2a1")
    draw.line((cx - 4, cy, cx + 4, cy), "#e3ba75")

    # Low boot bench against the wall beside the entry.
    for u in (75, 100):
        box(u, 4, u + 2, 15, 0, 11, ("#997056", "#704e3f", "#604236"))
    box(72, 3, 104, 17, 10, 13, ("#b3835d", "#8e6048", "#674737"))
    box(88, 6, 98, 13, 13, 16, ("#647b77", "#536c69", "#425854"))
    box(85, 5, 95, 12, 16, 18, ("#7d9086", "#637b75", "#506760"))
    # Paper sconce on the opposite side of the corner post.
    box(1, 25, 6, 37, 59, 81, ("#9f7550", "#d4a16e", "#efc580"), "#714b38")
    wall("v", 27, 35, 62, 77, "#f3d09b", "#a77148", 6)
    line([(6, 31, 63), (6, 31, 76)], "#d4a26d")

    # Cast iron radiator casts a shallow shadow over the floor.
    deck(4, 106, 21, 145, 0, "#9a7a64")
    for v in (108, 139):
        box(6, v, 17, v + 3, 0, 7, ("#716865", "#6b6461", "#4e4c4d"))
    box(5, 105, 17, 142, 5, 28, ("#a59b91", "#827a73", "#615d5b"), "#4c4440")
    for v in range(107, 141, 4):
        wall("v", v, v + 2, 6, 26, "#aea499", offset=18)
        line([(6, v, 28), (17, v, 28), (18, v, 26)], "#c3baaa")
    line([(12, 143, 12), (12, 148, 12), (12, 148, 1), (5, 148, 1)], "#574744", 3)
    line([(12, 143, 13), (12, 148, 13), (12, 148, 2)], "#a39183")
    cx, cy = point(12, 145, 15)
    draw.ellipse((cx - 2, cy - 1, cx + 3, cy + 2), "#9b734a", "#553e34")


if __name__ == "__main__":
    wall_sections()
    floor_sections()
    openings()
    shell.save(OUTPUT / "vestibule-shell.png", optimize=True)
    draw = ImageDraw.Draw(fixtures)
    furnishings()
    fixtures.save(OUTPUT / "vestibule-fixtures.png", optimize=True)
