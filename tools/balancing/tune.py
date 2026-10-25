"""Python mirror of Balancing.xlsx (Vessel Model v2 + rebirth route, typical and fastest profiles).

    py tools/balancing/tune.py [Balancing.xlsx]

Reads the blue inputs back from the workbook (Inputs, EXT_Budget, Rebirth route) and recomputes
the same formulas in Python, so the key numbers can be checked without Excel or pycel
(verify.py needs pycel). Prints realm hours, the route, first-reach days and the body checks.
"""
import sys
from openpyxl import load_workbook
p=sys.argv[1] if len(sys.argv)>1 else "Balancing.xlsx"
wb=load_workbook(p)
I=wb["Inputs"]; E=wb["EXT_Budget"]; RB=wb["Rebirth"]
v=lambda ref: I[ref].value
G,P,EFF,SP,CF,PK=v("B4"),v("B5"),v("B6"),v("B7"),v("B8"),v("B9")
OH=v("B20")
TYP=v("B10")*v("B11"); FAST=v("B21")*v("B22")+v("B24")+v("B25")*60*v("B26")*v("B27")*(1+0.25*v("B28"))/3600
TTR=v("B10")*v("B12"); FTR=v("B21")*v("B23"); STEP=v("B16")
UNIT=v("B33"); TBR=v("B59")  # unit scale (×100, 2026-10-25) and the Tempering base rate (÷ unit)
K=v("B60")  # refill boost (×4 while a pool is below Max, 2026-10-25)
R=[I[f"C{36+i}"].value for i in range(10)]
BASE=[I[f"E{36+i}"].value*UNIT for i in range(10)]; RR=[I[f"F{36+i}"].value*UNIT for i in range(10)]
TGT_T=[I[f"G{36+i}"].value for i in range(10)]; TGT_F=[I[f"H{36+i}"].value for i in range(10)]
GAIN=[I[f"I{36+i}"].value for i in range(10)]; QK=[I[f"J{36+i}"].value for i in range(10)]
S=[I[f"B{50+i}"].value for i in range(7)]; BB=[I[f"C{50+i}"].value*UNIT for i in range(7)]
EXB=[I[f"D{50+i}"].value for i in range(7)]; SG=[I[f"E{50+i}"].value for i in range(7)]; BK=[I[f"F{50+i}"].value for i in range(7)]
EXT=[]
for i in range(10):
    a,b,c,d,e=[E.cell(4+i,col).value for col in range(2,7)]
    EXT.append(a*b*c*(1+d*v("B17"))*e)
route=[(RB[f"B{r}"].value,RB[f"C{r}"].value,RB[f"D{r}"].value) for r in range(30,34)]

def pace(bases,ratef):
    rows=[];cum=0;mx=None;cur=None
    for i in range(len(bases)):
        for L in range(1,10):
            rate=ratef(i,L); work=bases[i]*G**(L-1)
            cost=SP*CF*work if L<9 else PK*CF*bases[i]*G**7
            nb=CF*bases[i]/G
            if mx is None: mx=nb;cur=nb
            elif L==1: mx=max(mx,nb)
            h=(max(0,min(mx,cost)-cur)/(K*rate)+max(0,cost-mx)/(EFF*rate))/3600
            rows.append((i,L,h,cum)); cum+=h
            cur=max(cur,cost)-cost; mx=max(mx,cost)
    return rows
Q=pace(BASE,lambda i,L: RR[i]*P**(L-1)*EXT[i])
B=pace(BB,lambda i,L: TBR*UNIT*STEP**i*P**(L-1)*EXB[i])
qcum=lambda r,L: next(c for i,l,h,c in Q if R[i]==r and l==L)
def body(eq):
    last=B[0]
    for row in B:
        if row[3]<=eq: last=row
    return last
bname=lambda row: f"{S[row[0]]} {row[1]}"
bgain=lambda row: sum(SG[:row[0]])+SG[row[0]]*(0.5+0.5*row[1]/9)
qgain=lambda r,L: sum(GAIN[:R.index(r)])+GAIN[R.index(r)]*(0.5+0.5*L/9)

print("EXT:",[round(x,2) for x in EXT])
print(f"Profiles: typical {TYP:.2f} Qi-h/day, fastest {FAST:.2f} (ratio {FAST/TYP:.2f}); train {TTR:.1f} / {FTR:.1f} h/day; overhead x{OH}")
print("\nFirst-life Qi hours per realm / level (h):")
for i,r in enumerate(R):
    hs=[h for j,l,h,c in Q if j==i]
    print(f"  {r}: total {sum(hs):8.2f} h | reach at {qcum(r,1):8.2f} h | levels " + " ".join(f"{h:.2f}" for h in hs))
print("\nFirst-life body hours per stage:")
for i,s in enumerate(S):
    hs=[h for j,l,h,c in B if j==i]; print(f"  {s}: {sum(hs):.1f} h (done at {B[9*i+8][3]+hs[-1]:.1f} h)")

F=1;Fb=1;Ff=1;cumq=0;karma=0;lives=[]
print("\nRoute:")
for k,(r,L,kind) in enumerate(route):
    H=qcum(r,L); life=H/F
    dt=life*OH/TYP; df=life*OH/FAST
    bt=body(dt*TTR*Fb); bf=body(df*FTR*Ff)
    lives.append((F,Fb,Ff,cumq))
    cumq+=life
    kq=QK[:R.index(r)+1]; kk=sum(kq)+sum(BK[:bt[0]+1]) if kind=="Rebirth" else 0; karma+=kk
    print(f"  Life {k+1} -> {r} {L} ({kind}): Qi x{F:.2f}, life {dt:.1f} d typ / {df:.1f} d fast; ends day {cumq*OH/TYP:.1f} / {cumq*OH/FAST:.1f}; body {bname(bt)} / {bname(bf)}; Karma +{kk} (total {karma})")
    if kind=="Rebirth": F+=qgain(r,L); Fb+=bgain(bt); Ff+=bgain(bf)
print("\nFirst reach (typical day / fastest day | targets | body then):")
nreb=[R.index(r)+1 for r,L,k in route if k=="Rebirth"]
for i in range(1,10):
    life=sum(1 for x in nreb if x<i+1)+1
    Fq,Fb_,Ff_,before=lives[life-1]
    into=qcum(R[i],1)/Fq
    dt=(before+into)*OH/TYP; df=(before+into)*OH/FAST
    bt=body(into*OH/TYP*TTR*Fb_); bf=body(into*OH/FAST*FTR*Ff_)
    print(f"  {R[i]}: life {life}  {dt:6.2f} / {df:6.2f} | {TGT_T[i]} / {TGT_F[i]} | {bname(bt)} / {bname(bf)}")
print(f"\nFirst life only (no rebirth), typical day to reach VB: {qcum('VB',1)*OH/TYP:.0f}")
