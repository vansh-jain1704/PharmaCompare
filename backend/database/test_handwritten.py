import os, sys
os.environ["DB_PORT"] = "3307"
sys.path.insert(0, r"C:\PharmaCompare\backend")
os.chdir(r"C:\PharmaCompare\backend")
sys.stdout.reconfigure(encoding="utf-8")
from app.config import Config
from app.services.ocr_service import extract_text
from app.services.medicine_matching_service import match_line

print("OCR_PROVIDER:", Config.OCR_PROVIDER, "| vision key set:", bool(Config.GOOGLE_VISION_API_KEY), "| gemini key set:", bool(Config.GEMINI_API_KEY), "| DB_PORT:", Config.DB_PORT)
img = r"C:\PharmaCompare\backend\uploads\prescriptions\1\8e29ea65d3da4dc08c408027741415d4.jpeg"
res = extract_text(img, "jpeg")
print("provider used:", res.get("provider"), "| confidence:", res.get("confidence"), "| readable:", res.get("readable"))
print("---- OCR text ----")
print(res.get("text"))
print("---- matching ----")
for line in res.get("lines", []):
    t = line["text"].strip()
    if not t:
        continue
    r = match_line(t)
    if r["status"] == "skipped":
        continue
    m = r.get("medicine") or {}
    guesses = [g.get("medicine_name") or g.get("name") for g in (r.get("guesses") or r.get("candidates") or [])][:3]
    print(f"{t!r:45} -> {r['status']:20} {m.get('medicine_name') or ''} {('guesses: ' + str(guesses)) if guesses and not m else ''}")
