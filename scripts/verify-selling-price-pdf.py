"""Independent 203-dpi raster check; local PyMuPDF/Pillow/zxing-cpp required."""
import json
from pathlib import Path
import fitz
import zxingcpp
from PIL import Image
path = Path('output/pdf/DoorGo_Selling_Price_Label_Review.pdf')
results = []
with fitz.open(path) as document:
    assert len(document) == 9
    for index, page in enumerate(document):
        assert page.rect.width == 288 and page.rect.height == 432
        raster = page.get_pixmap(matrix=fitz.Matrix(203 / 72, 203 / 72))
        bitmap = Image.frombytes('RGB', [raster.width, raster.height], raster.samples)
        codes = sorted(value.text for value in zxingcpp.read_barcodes(bitmap))
        expected = [] if index == 7 else sorted(['zz_DW_6380', '30MADSL'])
        assert codes == expected, (index + 1, codes)
        results.append({'page': index + 1, 'dpi': 203, 'decoded': codes})
path.with_name('DoorGo_Selling_Price_Barcode_Checks.json').write_text(json.dumps(results, indent=2))
print('PASS: nine exact 4 x 6 pages; all 16 expected Code 128 symbols decode at 203 dpi.')
