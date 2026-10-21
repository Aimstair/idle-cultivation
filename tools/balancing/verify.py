"""Evaluates every formula in Balancing.xlsx with pycel and prints the checks.
Needs `pip install pycel`. Without pycel, run tools/balancing/tune.py (Python mirror of the model)."""
import sys
sys.stdout.reconfigure(encoding="utf-8")
from pycel import ExcelCompiler
from openpyxl import load_workbook
p=sys.argv[1] if len(sys.argv)>1 else "Balancing.xlsx"
xl=ExcelCompiler(filename=p)
wb=load_workbook(p)
errs=[];n=0
for ws in wb.worksheets:
    for row in ws.iter_rows():
        for c in row:
            if isinstance(c.value,str) and c.value.startswith("="):
                n+=1
                try:
                    v=xl.evaluate(f"{ws.title}!{c.coordinate}")
                    if isinstance(v,str) and v.startswith("#"): errs.append((ws.title,c.coordinate,v,c.value))
                except Exception as e:
                    errs.append((ws.title,c.coordinate,repr(e)[:80],c.value))
print("formulas",n,"errors",len(errs))
for e in errs[:20]: print(e)
def rows(sheet,cols,r0,r1):
    for r in range(r0,r1+1):
        print([ (round(x,2) if isinstance(x,float) else x) for x in [xl.evaluate(f"{sheet}!{c}{r}") for c in cols]])
print("route milestones (realm, life, typical day, target, fastest day, target, status)"); rows("Checks","ABCDEFG",5,13)
print("VB goal"); rows("Checks","ABC",15,17)
print("body vs Qi"); rows("Checks","ABCD",21,26)
print("ext"); rows("Checks","ABCDE",30,35)
print("other"); rows("Checks","ABCD",39,44)
print("rebirth route"); rows("Rebirth","ABCFHJKLMOPRTUV",30,33)
