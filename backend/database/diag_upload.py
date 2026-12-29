import os, sys, json
sys.path.insert(0, r"C:\PharmaCompare\backend")
os.environ["DB_PORT"] = "3307"
os.chdir(r"C:\PharmaCompare\backend")
from app.db import get_connection

c = get_connection(); cur = c.cursor(dictionary=True)
def q(sql, *a):
    cur.execute(sql, a); return cur.fetchall()

print("users:", q("SELECT COUNT(*) n FROM Users")[0]["n"])
pres = q("SELECT * FROM Prescriptions ORDER BY prescription_id DESC LIMIT 3")
print("recent prescriptions:", len(pres))
for p in pres:
    print("\n=== prescription", p["prescription_id"], p["upload_date"], "status:", p["status"], "type:", p.get("prescription_type"))
    print("image:", p["image_path"], "exists:", os.path.exists(p["image_path"]) or os.path.exists(os.path.join("uploads", "prescriptions", os.path.basename(p["image_path"]))))
    for o in q("SELECT ocr_id, confidence_score, extracted_text FROM OCR_Results WHERE prescription_id=%s", p["prescription_id"]):
        print("OCR conf:", o["confidence_score"])
        print("OCR text:\n" + (o["extracted_text"] or "<EMPTY>")[:1500])
    cols = [r["Field"] for r in q("SHOW COLUMNS FROM Prescription_Medicines")]
    rows = q("SELECT * FROM Prescription_Medicines WHERE prescription_id=%s", p["prescription_id"])
    print("Prescription_Medicines rows:", len(rows))
    for r in rows[:15]:
        print({k: (str(v)[:80] if v is not None else None) for k, v in r.items()})
    print("Price_Comparison rows:", q("SELECT COUNT(*) n FROM Price_Comparison pc JOIN Prescription_Medicines pm ON pm.pm_id=pc.pm_id WHERE pm.prescription_id=%s", p["prescription_id"])[0]["n"] if "pm_id" in cols else "?")

print("\nSystem_Logs (last 15):")
for r in q("SELECT * FROM System_Logs ORDER BY 1 DESC LIMIT 15"):
    print({k: str(v)[:200] for k, v in r.items()})

home = os.path.expanduser("~")
md = os.path.join(home, ".EasyOCR", "model")
print("\nEasyOCR model dir:", md, os.listdir(md) if os.path.isdir(md) else "MISSING")

print("\nsearch test 'Dolo 650':", q("SELECT medicine_id, medicine_name, price FROM Medicines WHERE medicine_name LIKE %s LIMIT 3", "%Dolo 650%") if "price" in [r["Field"] for r in q("SHOW COLUMNS FROM Medicines")] else q("SELECT medicine_id, medicine_name FROM Medicines WHERE medicine_name LIKE %s LIMIT 3", "%Dolo 650%"))
