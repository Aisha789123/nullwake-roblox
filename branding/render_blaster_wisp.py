from pathlib import Path
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUTPUT = Path(__file__).resolve().parent
TEAL = "#65f8df"
GOLD = "#ffca7b"
INK = "#0b172a"
FONT = Path(os.environ["WINDIR"]) / "Fonts" / "arialbd.ttf"


def scene(size, origin, scale, cover=False):
    width, height = size
    base = Image.new("RGB", size)
    draw = ImageDraw.Draw(base)
    for y in range(height):
        t = y / height
        draw.line((0, y, width, y), fill=(int(13 + t * 11), int(25 + t * 10), int(46 + t * 21)))

    ox, oy = origin
    glow = Image.new("RGB", size)
    lights = ImageDraw.Draw(glow)
    lights.ellipse((ox + 70 * scale, oy + 115 * scale, ox + 420 * scale, oy + 475 * scale), fill="#123d49")
    lights.ellipse((ox + 275 * scale, oy + 40 * scale, ox + 472 * scale, oy + 266 * scale), fill="#713b45")
    base = Image.blend(base, glow.filter(ImageFilter.GaussianBlur(52 * scale)), .43)
    draw = ImageDraw.Draw(base)

    def xy(x, y):
        return (round(ox + x * scale), round(oy + y * scale))

    def polygon(points, color, outline=None, stroke=0):
        draw.polygon([xy(x, y) for x, y in points], fill=color, outline=outline, width=max(1, round(stroke * scale)))

    def line(points, color, stroke):
        draw.line([xy(x, y) for x, y in points], fill=color, width=max(1, round(stroke * scale)), joint="curve")

    def ellipse(x, y, w, h, color):
        draw.ellipse((xy(x, y), xy(x + w, y + h)), fill=color)

    # Break the portal outline behind the blaster silhouette.
    line([(119, 365), (77, 269), (116, 145), (231, 84), (293, 97)], "#3a8b92", 6)
    line([(389, 97), (450, 151), (478, 248), (437, 382), (325, 449), (237, 433)], "#25666f", 6)
    line([(109, 405), (165, 412), (183, 427)], "#438d94", 4)
    for x, y, radius in [(406, 86, 4), (441, 124, 3), (246, 165, 4), (117, 244, 3),
                           (388, 232, 3), (344, 76, 3), (465, 221, 2), (217, 408, 3)]:
        ellipse(x, y, radius * 2, radius * 2, GOLD if y < 230 else TEAL)

    # Original three-finned Wisp with an asymmetric glowing core.
    polygon([(294, 172), (275, 117), (321, 135), (339, 150), (330, 185)], "#885c98", GOLD, 3)
    polygon([(367, 141), (409, 114), (398, 167), (371, 186), (357, 162)], "#885c98", GOLD, 3)
    polygon([(357, 188), (374, 223), (351, 243), (329, 216), (332, 195)], "#885c98", GOLD, 3)
    ellipse(314, 132, 72, 75, "#fb895c")
    ellipse(322, 138, 58, 60, "#ffbd69")
    ellipse(334, 146, 36, 37, "#fff3c4")
    ellipse(348, 154, 7, 7, "#b96e5d")
    line([(311, 205), (285, 208), (273, 194)], "#f0a3ab", 3)
    line([(387, 187), (417, 174), (422, 160)], "#f0a3ab", 3)

    # Chunky sci-fi blaster with a readable stock, grip and muzzle.
    polygon([(82, 324), (106, 291), (178, 272), (185, 251), (260, 228), (320, 245),
             (373, 232), (398, 256), (382, 288), (302, 314), (277, 337), (240, 344),
             (259, 390), (212, 407), (174, 350), (114, 370), (85, 355)], INK, "#9ac0d0", 5)
    polygon([(110, 321), (200, 290), (211, 267), (262, 251), (321, 268), (371, 251),
             (377, 268), (296, 297), (253, 319), (131, 344)], "#31475c")
    polygon([(194, 355), (225, 344), (243, 381), (221, 391)], "#263b52")
    line([(130, 324), (198, 301), (215, 287), (262, 273), (301, 280), (365, 260)], TEAL, 8)
    line([(403, 254), (461, 236)], TEAL, 6)
    line([(406, 263), (442, 252)], "#a5ffed", 3)
    line([(216, 369), (228, 365)], "#8a769b", 4)

    if cover:
        font = lambda n: ImageFont.truetype(str(FONT), n)
        draw.rounded_rectangle((76, 194, 92, 274), radius=6, fill=TEAL)
        draw.text((108, 198), "NULLWAKE", font=font(94), fill="#edf8ff")
        draw.text((110, 307), "E X T R A C T I O N", font=font(34), fill=TEAL)
        draw.line((113, 365, 502, 365), fill="#3c687b", width=2)
        draw.text((111, 397), "FIGHT. COLLECT. ESCAPE.", font=font(26), fill="#d0dfed")
    return base


if __name__ == "__main__":
    scene((1024, 1024), (0, 0), 2).resize((512, 512), Image.Resampling.LANCZOS).save(OUTPUT / "BlasterWispIcon.png")
    scene((1280, 720), (620, 53), 1.32, cover=True).save(OUTPUT / "BlasterWispThumbnail.png")
