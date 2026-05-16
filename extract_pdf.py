from pathlib import Path
from itertools import islice
import PyPDF2

path = Path(r'C:/Users/LENOVO/AppData/Local/Packages/5319275A.WhatsAppDesktop_cv1g1gvanyjgm/LocalState/sessions/7F572BE4D0B5660F1FBD593E79C223A0E5FC6831/transfers/2026-20/CLOUD COMPUTING (AWSAzure) P2 2.pdf')
output_path = Path('pdf_text.txt')
print('EXISTS' if path.exists() else 'MISSING')
with path.open('rb') as f:
    reader = PyPDF2.PdfReader(f)
    text_lines = []
    text_lines.append(f'PAGES {len(reader.pages)}')
    for i, page in enumerate(reader.pages):
        text_lines.append(f'=== PAGE {i+1} ===')
        text_lines.append(page.extract_text() or '')
    output_path.write_text('\n'.join(text_lines), encoding='utf-8')
    print(f'WROTE {output_path} ({len(text_lines)} lines)')
