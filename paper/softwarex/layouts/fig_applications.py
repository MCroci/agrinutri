"""Candidate figure: the applications of agrinutri, from the territory to the cell, around one balance.

Six use cases, each with who uses it, what it answers, the functions and the output; coloured by scale
(territory and farm in blue, field in green, within field in purple, cross-cutting in grey).
Run from paper/softwarex/:  python layouts/fig_applications.py
"""
from matplotlib.patches import FancyArrowPatch, FancyBboxPatch

import pubfig

p = pubfig.set_style("elsevier")
fig, ax = pubfig.new_figure(width=160.0, aspect=0.62, journal="elsevier")
ax.set_xlim(0, 19); ax.set_ylim(0, 11.8); ax.axis("off")
FS, FT = 8.0, 7.0
TER = ("#0072B2", "#E3EEF7")
FLD = ("#009E73", "#E0F2EB")
CEL = ("#6A51A3", "#ECE8F4")
ALL = ("0.25", "0.94")


def card(x, y, w, h, col, title, who, what, fun, out):
    ec, fc = col
    ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.02,rounding_size=0.18",
                                mutation_scale=1, fc=fc, ec=ec, lw=0.9))
    ax.text(x + 0.18, y + h - 0.2, title, ha="left", va="top", fontsize=FS, fontweight="bold", color=ec)
    ax.text(x + 0.18, y + h - 0.68, who, ha="left", va="top", fontsize=FT, style="italic", color="0.25")
    ax.text(x + 0.18, y + h - 1.12, what, ha="left", va="top", fontsize=FT, linespacing=1.25)
    ax.text(x + 0.18, y + h - 2.02, fun, ha="left", va="top", fontsize=FT - 0.5, family="monospace",
            linespacing=1.3, color="0.15")
    ax.text(x + 0.18, y + 0.24, out, ha="left", va="bottom", fontsize=FT, fontweight="bold", color=ec)


W, H = 5.9, 3.55
cols = [0.25, 6.55, 12.85]
top, bot = 7.95, 0.35
card(cols[0], top, W, H, TER, "Territorial planning", "regions, water and nitrate agencies",
     "N requirement of thousands of fields,\nyear by year and weather scenarios",
     "farm_balance()\nspatial_N_balance()", "kt N per year, maps")
card(cols[1], top, W, H, TER, "Farm advisory", "advisors, farmers, cooperatives",
     "N, P and K plan for every plot;\norganic and mineral split; limits",
     "plan_distribution()\ncheck_MAS()", "plan per plot, flags")
card(cols[2], top, W, H, FLD, "Rotation and scenarios", "agronomists, researchers",
     "dose through the years: crop, yield,\nprevious crop, rainfall",
     "N_balance()\nP_balance()  K_balance()", "terms and doses per year")
card(cols[0], bot, W, H, CEL, "Precision fertilisation", "contractors, precision farmers",
     "Sentinel-2 or UAV diagnosis to a\nvariable-rate map with the same total",
     "compute_NNI_from_S2()\nbuild_strip_prescription()", "ISOXML, Shapefile, KML")
card(cols[1], bot, W, H, CEL, "On-farm experimentation", "farmers with researchers",
     "test the recommended dose in strips\nwith the farm spreader",
     "design_strip_trial()\nexport_prescription()", "randomised strip trial")
card(cols[2], bot, W, H, ALL, "Research and teaching", "universities, model developers",
     "uncertainty, other schemes, coupling\nwith crop models; exercises",
     "agrinutri_tables()\nrun_app()", "reusable, inspectable code")

# the hub: one balance, every scale
hx, hy, hw, hh = 4.3, 4.45, 10.4, 2.9
ax.add_patch(FancyBboxPatch((hx, hy), hw, hh, boxstyle="round,pad=0.02,rounding_size=0.25",
                            mutation_scale=1, fc="white", ec="0.15", lw=1.4))
ax.text(9.5, hy + hh - 0.3, "agrinutri: one nutrient balance at every scale", ha="center", va="top",
        fontsize=FS + 1, fontweight="bold")
ax.text(9.5, hy + hh - 0.95, r"N = A − B + C + D − E − F − G   ·   P$_2$O$_5$ and K$_2$O", ha="center", va="top",
        fontsize=FS, color=TER[0], fontweight="bold")
scales = [("Territory", TER), ("Farm", TER), ("Field, years", FLD), ("Within field", CEL)]
sx = [5.0, 7.45, 9.9, 12.35]
for (lab, col), x in zip(scales, sx):
    ax.add_patch(FancyBboxPatch((x, hy + 0.22), 2.15, 0.8, boxstyle="round,pad=0.02,rounding_size=0.12",
                                mutation_scale=1, fc=col[1], ec=col[0], lw=0.8))
    ax.text(x + 1.075, hy + 0.62, lab, ha="center", va="center", fontsize=FT, color=col[0], fontweight="bold")
for x0, x1 in zip(sx[:-1], sx[1:]):
    ax.add_patch(FancyArrowPatch((x0 + 2.18, hy + 0.62), (x1 - 0.03, hy + 0.62), arrowstyle="-|>",
                                 mutation_scale=7, lw=0.7, color="0.35"))
ax.text(9.5, hy + 1.42, "every term returned  ·  coefficients as replaceable tables  ·  field mean kept",
        ha="center", va="center", fontsize=FT, color="0.25")

# links from the hub to the cards
for cx in cols:
    ax.add_patch(FancyArrowPatch((cx + W / 2, hy + hh + 0.02), (cx + W / 2, top - 0.03), arrowstyle="-|>",
                                 mutation_scale=7, lw=0.7, color="0.45"))
    ax.add_patch(FancyArrowPatch((cx + W / 2, hy - 0.02), (cx + W / 2, bot + H + 0.03), arrowstyle="-|>",
                                 mutation_scale=7, lw=0.7, color="0.45"))

pubfig.save_figure(fig, "layouts/fig_applications", journal="elsevier", kind="lineart", formats=["png", "pdf"])
