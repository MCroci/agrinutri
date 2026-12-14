# Fig. 2: the web interface (run_app()) on the CERZOO data. Screenshots taken at 1440 px width, device scale 2:
# figures/app/app_farm.png (Farm tab, cerzoo_farm.geojson uploaded, P and K ticked, urea, dry class) and
# figures/app/app_nni.png (Precision N > NNI (S2 L2A, GPR), maize, field F02 = data/rs_field.geojson, scenes of
# 20 July - 15 August 2025, scene of 29 July 2025). This script crops them and puts them side by side.
from PIL import Image, ImageDraw, ImageFont
a = Image.open("figures/app/app_farm.png").convert("RGB").crop((0, 0, 2880, 2340))
b = Image.open("figures/app/app_nni.png").convert("RGB").crop((0, 0, 2880, 2930))
h = 2340
b = b.resize((round(b.width * h / b.height), h), Image.LANCZOS)
gap, top = 60, 110
W = a.width + gap + b.width
out = Image.new("RGB", (W, h + top), "white")
out.paste(a, (0, top)); out.paste(b, (a.width + gap, top))
d = ImageDraw.Draw(out)
try:
    f = ImageFont.truetype("arialbd.ttf", 80)
except OSError:
    f = ImageFont.load_default()
d.text((10, 10), "(a) Farm", fill="black", font=f)
d.text((a.width + gap + 10, 10), "(b) Precision N: Sentinel-2 NNI", fill="black", font=f)
out.save("figures/fig2_app.png", dpi=(300, 300))
out.save("figures/fig2_app.pdf", resolution=300)
print(out.size)
