from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import os
out = Path(__file__).resolve().parent
font_dir = Path(os.environ["WINDIR"]) / "Fonts"
def font(name, size):
    return ImageFont.truetype(str(font_dir / name), size)
def icon():
    im = Image.new("RGB", (1024, 1024), "#0c1522")
    d = ImageDraw.Draw(im)
    d.polygon([(512,142),(836,346),(836,678),(512,882),(188,678),(188,346)], fill="#17283e", outline="#364c69", width=12)
    d.polygon([(512,222),(766,382),(766,644),(512,804),(258,644),(258,382)], outline="#58f5df", width=22)
    d.line([(216,512),(316,512)], fill="#ab71ff", width=10)
    d.line([(708,512),(808,512)], fill="#ab71ff", width=10)
    d.polygon([(546,296),(390,536),(494,536),(464,722),(636,456),(532,456)], fill="#58f5df")
    im.resize((512,512), Image.Resampling.LANCZOS).save(out / "Icon.png")
def thumbnail():
    im = Image.new("RGB", (1280, 720))
    d = ImageDraw.Draw(im)
    for y in range(720):
        d.line([(0,y),(1279,y)], fill=tuple(round(a+(b-a)*y/719) for a,b in zip((16,27,44),(53,33,79))))
    d.polygon([(0,548),(1280,450),(1280,720),(0,720)], fill="#0d1726")
    d.polygon([(781,128),(1019,95),(1160,243),(1122,504),(922,589),(762,457),(739,240)], fill="#17283e", outline="#58f5df", width=12)
    d.polygon([(962,169),(845,349),(932,342),(896,499),(1028,284),(942,289)], fill="#ab71ff")
    for line in [[(963,541),(963,720)],[(885,561),(804,720)],[(1043,554),(1141,720)]]:
        d.line(line, fill="#297d83", width=4)
    d.text((76,225),"NULLWAKE",fill="#edf7ff",font=font("arialbd.ttf",102))
    d.text((82,342),"E X T R A C T I O N",fill="#58f5df",font=font("arialbd.ttf",42))
    d.text((82,447),"Enter. Discover. Survive. Escape.",fill="#aebdd2",font=font("arial.ttf",26))
    im.save(out / "Thumbnail.png")
icon()
thumbnail()
