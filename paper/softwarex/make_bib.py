"""Collect the references cited in agrinutri_SoftwareX.md from the project .bib files.

Run from paper/softwarex/:  python make_bib.py
"""
import re

# every key cited in the manuscript, except the package itself (written below)
KEYS = sorted(set(re.findall(r"(?<![\w.])@([A-Za-z0-9_]+)", open("agrinutri_SoftwareX.md", encoding="utf-8").read()))
              - {"agrinutri2026"})

EU2115 = r"""@misc{eu2021_2115,
  author = {{European Parliament and Council of the European Union}},
  title = {Regulation ({EU}) 2021/2115 establishing rules on support for strategic plans to be drawn up by Member States under the common agricultural policy ({CAP} Strategic Plans), Article 15(4)(g)},
  year = {2021},
  howpublished = {Official Journal of the European Union, L 435, 6.12.2021},
  url = {https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32021R2115}
}"""

NFERT = r"""@misc{agrinutri2026,
  author = {Croci, Michele and Impollonia, Giorgio and Ferrarini, Andrea and Fiorini, Andrea and Ragazzi, Manuele and Franceschi, Nicolaj and Tabaglio, Vincenzo and Amaducci, Stefano},
  title = {{agrinutri}: Nutrient Balances, Variable-Rate Fertilisation and Emission Footprints. {R} package version 1.3.3},
  year = {2026},
  howpublished = {\url{https://github.com/mcroci/agrinutri}},
  doi = {10.5281/zenodo.24719779}
}"""

EXTRA = [r"""@article{hillier2011,
  author = {Hillier, Jonathan and Walter, Christof and Malin, Daniella and Garcia-Suarez, Tirma and Mila-i-Canals, Llorenc and Smith, Pete},
  title = {A farm-focused calculator for emissions from crop and livestock production},
  journal = {Environmental Modelling \& Software},
  volume = {26},
  number = {9},
  pages = {1070--1078},
  year = {2011},
  doi = {10.1016/j.envsoft.2011.03.014}
}""", r"""@misc{ipcc2019,
  author = {{IPCC}},
  title = {2019 Refinement to the 2006 {IPCC} Guidelines for National Greenhouse Gas Inventories, Volume 4, Chapter 11: {N2O} emissions from managed soils, and {CO2} emissions from lime and urea application},
  year = {2019},
  howpublished = {IPCC, Switzerland},
  url = {https://www.ipcc-nggip.iges.or.jp/public/2019rf/vol4.html}
}""", r"""@misc{emep2023,
  author = {{European Environment Agency}},
  title = {{EMEP/EEA} air pollutant emission inventory guidebook 2023, Chapter 3.D: Crop production and agricultural soils},
  year = {2023},
  howpublished = {EEA Report 06/2023, Publications Office of the European Union, Luxembourg},
  url = {https://www.eea.europa.eu/publications/emep-eea-guidebook-2023}
}""", r"""@misc{ispra2026,
  author = {{ISPRA}},
  title = {Italian Greenhouse Gas Inventory 1990--2024. National Inventory Document 2026},
  year = {2026},
  howpublished = {ISPRA Reports 428/2026, Istituto Superiore per la Protezione e la Ricerca Ambientale, Rome},
  url = {https://www.isprambiente.gov.it/en/publications/reports/national-inventory-document-2026-italian-greenhouse-gas-inventory-1990-2024}
}""", r"""@misc{hoxha2018,
  author = {Hoxha, A. and Christensen, B.},
  title = {The carbon footprint of fertiliser production: regional reference values},
  year = {2018},
  howpublished = {Proceedings 805, International Fertiliser Society},
  url = {https://www.fertilizerseurope.com/wp-content/uploads/2020/01/The-carbon-footprint-of-fertilizer-production_Regional-reference-values.pdf}
}"""]

txt = "\n".join(open(f, encoding="utf-8").read()
                for f in ("references_intl.bib", "../references.bib", "../references_review.bib", "../sat/references_extra.bib"))  # first match wins
txt += chr(10) + EU2115 + chr(10) + chr(10).join(EXTRA)
entries = re.split(r"\n(?=@)", txt)
out = []
for k in KEYS:
    hit = [e.strip() for e in entries if re.match(r"@\w+\{" + re.escape(k) + ",", e.strip())]
    if not hit:
        raise SystemExit(f"missing reference {k}")
    out.append(hit[0])
out.append(NFERT)
with open("references.bib", "w", encoding="utf-8", newline="\n") as fh:
    fh.write("\n\n".join(out) + "\n")
print(f"{len(out)} entries")
