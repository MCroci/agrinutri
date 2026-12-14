# Word downsamples figures to ~200 ppi (Fig. 2 also to JPEG) when it exports the manuscript to PDF.
# This puts the full-resolution PNGs of the DOCX back into the PDF, matching images by aspect ratio.
# Usage (from paper/softwarex/): python pdf_fullres.py manuscript.docx manuscript.pdf
import sys, io, zipfile
import fitz
from PIL import Image

docx, pdf = sys.argv[1], sys.argv[2]
z = zipfile.ZipFile(docx)
media = []
for n in z.namelist():
    if n.startswith("word/media/") and n.lower().endswith(".png"):
        b = z.read(n)
        w, h = Image.open(io.BytesIO(b)).size
        media.append((w / h, b, n))

doc = fitz.open(pdf)
done = set()
for page in doc:
    for img in page.get_images(full=True):
        xref, w, h = img[0], img[2], img[3]
        if xref in done or w < 600:
            continue
        r, b, n = min(media, key=lambda m: abs(m[0] - w / h))
        assert abs(r - w / h) < 0.01, (page.number + 1, w, h, n)
        im = Image.open(io.BytesIO(b)).convert("RGB")
        # overwrite the image object in place, so the page keeps its single reference to it
        doc.update_object(xref, f"<< /Type /XObject /Subtype /Image /Width {im.width} /Height {im.height} "
                                "/ColorSpace /DeviceRGB /BitsPerComponent 8 >>")
        doc.update_stream(xref, im.tobytes(), compress=True)
        done.add(xref)
        print(f"page {page.number + 1}: {w}x{h} -> {n} {im.size}")
doc.save(pdf + ".tmp", garbage=3, deflate=True)
doc.close()
import os
os.replace(pdf + ".tmp", pdf)
