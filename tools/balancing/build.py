"""Builds Balancing.xlsx (formulas only; values recalculate on open).

    py tools/balancing/build.py Balancing.xlsx

Model: Vessel Model v2 (no cap, costs paid from current, break as soon as current >= cost),
plus the recommended rebirth route, for two player profiles (typical / fastest).
tools/balancing/tune.py mirrors these formulas in Python (and reads the inputs back from the
workbook) so the key numbers can be checked without Excel or pycel.
"""
import sys
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment, Side
from openpyxl.comments import Comment
from openpyxl.formatting.rule import FormulaRule
OUT=sys.argv[1] if len(sys.argv)>1 else "Balancing.xlsx"
F_="Arial"
BLUE=Font(name=F_,color="0000FF"); BLACK=Font(name=F_); GREEN=Font(name=F_,color="008000")
BOLD=Font(name=F_,bold=True); TITLE=Font(name=F_,bold=True,size=14); HDR=Font(name=F_,bold=True,color="FFFFFF")
HFILL=PatternFill("solid",fgColor="4B3B7A"); YEL=PatternFill("solid",fgColor="FFFF00"); SEC=PatternFill("solid",fgColor="E8E2F4")
OKF=PatternFill("solid",fgColor="C6EFCE"); BADF=PatternFill("solid",fgColor="FFC7CE")
def hdr(ws,row,labels,col=1):
    for i,l in enumerate(labels):
        c=ws.cell(row=row,column=col+i,value=l); c.font=HDR; c.fill=HFILL; c.alignment=Alignment(wrap_text=True,vertical="center")
def put(ws,ref,val,font=BLACK,fmt=None,fill=None,note=None):
    c=ws[ref]; c.value=val; c.font=font
    if fmt: c.number_format=fmt
    if fill: c.fill=fill
    if note: c.comment=Comment(note,"Design docs")
    return c
def widths(ws,w):
    for k,v in w.items(): ws.column_dimensions[k].width=v

# ---------- data (retuned 2026-10-21: fastest player reaches VB in ~30 days) ----------
# name, abbrev, tier, BASE, REALM_RATE, target reach day typical, target reach day fastest, REALM_GAIN, Qi Karma add, retuned?
# Target days QC-MA moved 2026-10-25 to the refill boost x4 results (user chose the faster game; was VB 40 / 22).
# GA and Ascension stay M3 targets (old BASE), not route results.
realms=[("Meridian Opening","MO","T1",15,0.6,0,0,0,0,False),
("Qi Condensation","QC","T1",50,1,0.01,0.01,0,0,False),
("Qi Sea","QS","T1",250,2,0.03,0.02,0,0,False),
("Foundation Establishment","FE","T2",12000,5,0.08,0.05,0,0,False),
("Golden Core","GC","T3",4e5,25,0.7,0.4,0.5,2,False),
("Nascent Soul","NS","T4",1.5e7,125,4.5,2.5,1,3,True),
("Soul Formation","SF","T5",3.5e8,625,14.6,8.0,2,4,True),
("Void Breaking","VB","T6",3.0e9,3125,23,12.5,4,5,True),
("Mahayana","MA","T7",2.7e10,15625,31,17,8,6,False),
("Great Ascension","GA","T8–T9",4.6e11,78125,110,60,16,7,False)]
ext_in=[(1,1,1,0,1),(1.1,1.05,1,0,1),(1.1,1.06,1,0.003,1),(1.25,1.17,1.2,0.01,1.1),(1.4,1.31,1.35,0.02,1.1),(1.65,1.40,1.5,0.04,1.1),
(2.05,1.57,1.7,0.1,1.1),(2.3,1.70,2.0,0.2,1.1),(2.85,1.85,2.3,0.33,1.1),(3.6,2.0,2.6,0.6,1.1)]
doc_ext=[1,1.15,1.2,2.0,2.9,4.3,None,None,None,None]  # 03-Economy EXT line (updated 2026-10-21 to the budget)
# stage, BODY_BASE, EXT_body, STAGE_GAIN, Body Karma add, era note, retuned?
stages=[("Copper Skin",400,1,0,0,"done in FE (first session)",False),("Iron Bone",12500,1.5,0.5,1,"done in GC",False),
("Silver Marrow",1.1e6,2.5,1,2,"done around NS peak",True),("Jade Flesh",2.9e7,4,2,3,"done around VB reach",True),
("Golden Body",2.9e8,6,4,4,"mid/late around MA reach",True),("Diamond Vajra Body",3.2e9,9,8,5,"MA–GA (M3)",True),
("Immortal Body",2.1e10,13,16,6,"GA+ (M3)",True)]
# recommended rebirth route: (realm, level, kind)
route=[("GC",9,"Rebirth"),("NS",5,"Rebirth"),("NS",9,"Rebirth"),("MA",1,"Final")]

wb=Workbook()
# ---------- Guide ----------
ws=wb.active; ws.title="Guide"
lines=[("Idle Cultivation: Balancing Model (Vessel Model v2, retuned 2026-10-21)",TITLE),("",None),
("What this is",BOLD),("A working model of the progression math from 03-Economy.md, 02-Systems.md §0 (Vessel Model v2) and content/*.md. Change the blue inputs and every sheet recalculates.",BLACK),("",None),
("Color legend",BOLD),("Blue text = input you can change · Black = formula · Green = pulled from another sheet · Yellow fill = value retuned 2026-10-21",BLACK),("",None),
("Pacing goal (decided 2026-10-21, moved 2026-10-25)",BOLD),
("The v1.0 content tops out at Void Breaking. The TYPICAL player (40/30/30 split, 12 effective h/day, no tapping, no ad boosts) reaches VB around day 23; the FASTEST realistic player (plays daily, good split, free ad boosts, taps a little, buys nothing) around day 12.5. Both follow the recommended rebirth route. 2026-10-25 refill boost ×4, user chose faster: before the boost these were day 40 / 22.",BLACK),("",None),
("Sheets",BOLD),
("Inputs: global constants, both player profiles, the realm table (BASE, REALM_RATE, target days, rebirth gains, Karma) and the body-stage table.",BLACK),
("Unit scale (Inputs B33, 2026-10-25): every Qi, Tempering and HP amount is ×100 (big numbers: a QC tap reads +100, not +1). BASE, REALM_RATE, BODY_BASE and the Tempering base rate (B59) are entered ÷ the unit; amounts and rates scale together, so no hour or day changes. Pacing sheets show game units.",BLACK),
("EXT_Budget: builds each realm's Qi multiplier (EXT) from grounds × Talisman × method × achievements × element match.",BLACK),
("Refill boost (Inputs B60, 2026-10-25): while a pool is below Max, every rate-driven refill (Meditate, Train, base regen in Battle) runs ×4; at full it drops back to 1× and growth stays 25% of the plain rate. Refill time = deficit ÷ (4 × rate). The user chose the faster game, so the target days moved to the new results.",BLACK),
("Qi_Pacing: level-by-level Vessel Model v2 for all 10 Mortal realms (boosted refill + growth until current covers the cost), first-life hours.",BLACK),
("Body_Pacing: the same for the 7 body stages (Train time).",BLACK),
("Rebirth: stacked Qi/Body gains, Karma, the rebirth route (edit the blue rebirth points) and the first-reach day of every realm for both profiles.",BLACK),
("Grounds_Economy: Spirit Stone income per tier vs Cultivation Ground upkeep.",BLACK),
("Checks: route milestones vs targets, body stage vs the Qi realm, EXT sanity, other checks.",BLACK),("",None),
("How to tune",BOLD),
("1. Look at Checks §1. Days are on the rebirth route, not a single life.",BLACK),
("2. A realm's BASE moves the reach day of the NEXT realm. Tune top to bottom.",BLACK),
("3. The fastest/typical gap comes only from the profiles on Inputs (play hours, split, ad boosts, tapping). Overheads apply to both.",BLACK),("",None),
("Model simplifications",BOLD),
("· The player breaks through as soon as current Qi covers the cost (Vessel Model v2, no cap). Waiting longer and chaining gives about the same total.",BLACK),
("· Qi hours are multiplied by the gate overhead (Inputs B20: materials, success rolls, tribulation prep; docs: +20–40%).",BLACK),
("· Within a life, Qi rate = first-life rate × the life's rebirth multiplier. Karma perks (Lingering Qi, Prodigy start) are ignored, so the route is slightly pessimistic.",BLACK),
("· Body resets every life; each life's body progress = Train hours × Body multiplier, read off Body_Pacing.",BLACK),
("· MA and GA keep their old BASE (M3 content); their target days are targets, not route results.",BLACK)]
for i,(t,f) in enumerate(lines,1):
    c=ws.cell(row=i,column=1,value=t)
    if f: c.font=f
    c.alignment=Alignment(wrap_text=True)
widths(ws,{"A":120})

# ---------- Inputs ----------
wi=wb.create_sheet("Inputs")
put(wi,"A1","Inputs",TITLE)
put(wi,"A3","Global constants",BOLD,fill=SEC); put(wi,"B3","Value",BOLD,fill=SEC); put(wi,"C3","Note / source",BOLD,fill=SEC)
glob=[("Cost growth per level (G)",1.15,"0.00","03-Economy: work × 1.15 per level"),                        #4
("Rate growth per level (P)",1.10,"0.00","03-Economy: rate × 1.10 per level"),                              #5
("Expansion efficiency",0.25,"0%","Vessel Model: 4 points → +1 Max while full (no cap)"),                    #6
("Level cost (share of cap scale)",0.8,"0%","cost(R,L) = 0.8 × cap(R,L); gate cost = cap(R,9)"),            #7
("Cap scale factor (cap = factor × work)",0.76,"0.00","03-Economy cap(R,L) = 0.76 × work"),                  #8
("Peak cap multiplier (level 9)",1.6,"0.0","cap(R,9) = 1.6 × cap(R,8)"),                                    #9
("Typical: effective hours per day",12,"0","Online + offline within the 8 h cap, 3–6 check-ins"),           #10
("Typical: Meditate share",0.4,"0%","Activity split assumption (03-Economy)"),                               #11
("Typical: Train share",0.3,"0%","Activity split assumption"),                                              #12
("Typical: Battle share","=1-B11-B12","0%","Remainder"),                                                    #13
("Base regen (% of full rate)",0.1,"0%","Always on; refills only, never grows Max"),                         #14
("Offline combat efficiency",0.8,"0%","Decision #8"),                                                        #15
("Body stage rate step",4,"0","Tempering rate × 4 per body stage"),                                         #16
("Achievement Qi bonus at 100%",3.0,"0%","Decision #62: +300% total"),                                      #17
("Stone income growth per tier (T5+)",7,"0","03-Economy: ×7 per tier from SF"),                             #18
("Target upkeep share of income",0.12,"0%","15-Cultivation-Grounds: about 10–15%"),                         #19
("Gate overhead on Qi time (both profiles)",1.25,"0.00","Materials, success rolls, tribulation prep: docs say +20–40%"),  #20
("Fastest: effective hours per day",14,"0","Checks in every few hours while awake, collects right before and after sleep"), #21
("Fastest: Meditate share",0.45,"0%","Battles only as much as gear/materials need"),                         #22
("Fastest: Train share",0.30,"0%","Keeps the body about one step behind Qi"),                               #23
("Fastest: Qi Surge hours on Meditate per day",2,"0.0","Ad boost ×2 Qi for 2 h, 3 per day; about 2 of the 6 h land on Meditate"), #24
("Fastest: tapping minutes per day",5,"0","A reasonable amount of active tapping"),                         #25
("Fastest: taps per second while tapping",6,"0","Max is 10 per second"),                                    #26
("Tap gain (seconds of rate per tap)",1,"0.0","Decided 2026-10-21: one tap = one second of the current rate"), #27
("Fastest: Steady Palm ranks",0,"0","Karma perk, +25% tap gain per rank (max 4); 0 = conservative"),         #28
("Typical: Qi-equivalent Meditate hours per day","=B10*B11","0.00","No tapping, no ad boosts"),            #29
("Fastest: Qi-equivalent Meditate hours per day","=B21*B22+B24+B25*60*B26*B27*(1+0.25*B28)/3600","0.00","Meditate + Qi Surge bonus + taps"), #30
("Typical: Train hours per day","=B10*B12","0.00",""),                                                     #31
("Fastest: Train hours per day","=B21*B23","0.00",""),                                                     #32
("Unit scale (× on every Qi, Tempering and HP amount)",100,"#,##0","Decided 2026-10-25 (big numbers): BASE, REALM_RATE, BODY_BASE and the Tempering base rate are entered ÷ this and multiplied by it; amounts and rates both scale, so hours and days don't change")]  #33
for i,(l,v,fmt,n) in enumerate(glob):
    r=4+i; put(wi,f"A{r}",l); put(wi,f"B{r}",v,BLUE if not str(v).startswith("=") else BLACK,fmt); put(wi,f"C{r}",n)
for r in (10,11,12,20,21,22,24): wi[f"B{r}"].fill=YEL
wi["B33"].fill=YEL
RT0=36  # first realm row
put(wi,"A34","Mortal Plane realms",BOLD,fill=SEC)
hdr(wi,35,["Idx","Realm","Abbrev","Tier","BASE (L1 work, × unit)","REALM_RATE (× unit)","Target reach day · typical","Target reach day · fastest","REALM_GAIN","Qi Karma add","EXT override (blank = use EXT_Budget)"])
for i,(name,ab,tier,base,rr,tdt,tdf,gain,karma,ret) in enumerate(realms):
    r=RT0+i
    put(wi,f"A{r}",i+1); put(wi,f"B{r}",name); put(wi,f"C{r}",ab); put(wi,f"D{r}",tier)
    put(wi,f"E{r}",base,BLUE,"#,##0" if base<1e7 else "0.00E+00",YEL if ret else None,"Retuned 2026-10-21 (typical player reaches VB at ~day 40, fastest ~day 22)." if ret else None)
    tnote="2026-10-25 refill boost ×4, user chose faster: moved to the new route result (was VB 40 / 22)." if 0<i<9 else None
    put(wi,f"F{r}",rr,BLUE,"#,##0.0"); put(wi,f"G{r}",tdt,BLUE,"0.00",note=tnote); put(wi,f"H{r}",tdf,BLUE,"0.00",note=tnote); put(wi,f"I{r}",gain,BLUE,"0.0"); put(wi,f"J{r}",karma,BLUE,"0")
    put(wi,f"K{r}",None,BLUE,"0.00")
put(wi,"B46","Ascension (GA complete)"); put(wi,"C46","ASC"); put(wi,"G46",180,BLUE,"0"); put(wi,"H46",98,BLUE,"0")
put(wi,"A47","Target days: content/00-Registry.md §2 (rebirth route, both profiles); QC–MA moved 2026-10-25 to the refill boost ×4 results (user chose faster). GA and Ascension are M3 targets (old BASE kept). REALM_GAIN and Karma: 03-Economy / content/12-Rebirth.")
BT0=50
put(wi,"A48","Body stages",BOLD,fill=SEC)
hdr(wi,49,["Idx","Stage","BODY_BASE (L1 work, × unit)","EXT_body","STAGE_GAIN","Body Karma add","Intended timing (body trails Qi by about one step)"])
for i,(name,bb,ex,gain,k,era,ret) in enumerate(stages):
    r=BT0+i
    put(wi,f"A{r}",i+1); put(wi,f"B{r}",name)
    put(wi,f"C{r}",bb,BLUE,"#,##0" if bb<1e7 else "0.00E+00",YEL if ret else None,"Retuned 2026-10-21 to the rebirth route." if ret else None)
    put(wi,f"D{r}",ex,BLUE,"0.0"); put(wi,f"E{r}",gain,BLUE,"0.0"); put(wi,f"F{r}",k,BLUE,"0"); put(wi,f"G{r}",era)
put(wi,"A58","EXT_body = baths, Ring, Training Ground, mastery (assumed). Targets: content/02-Body.md.")
put(wi,"A59","Tempering base rate (per s at Copper Skin 1, before EXT_body; × unit)"); put(wi,"B59",1.0,BLUE,"0.00")
put(wi,"C59","Tempering rate = this × Unit scale × 4 per stage × 1.10 per layer (content/02-Body). Was an implicit 1.0 before 2026-10-25.")
put(wi,"A60","Refill boost (× rate while a pool is below Max)"); put(wi,"B60",4,BLUE,"0.0",YEL)
put(wi,"C60","Decided 2026-10-25 (user: refills feel slow): every rate-driven refill (Meditate, Train, base regen) runs × this until the pool is full, then 1× again; growth past full is never boosted. Taps and pills are not boosted.")
widths(wi,{"A":44,"B":26,"C":16,"D":10,"E":16,"F":12,"G":18,"H":18,"I":12,"J":12,"K":22})
wi.freeze_panes="A4"
BASE_RNG=f"Inputs!$E${RT0}:$E${RT0+9}"; RR_RNG=f"Inputs!$F${RT0}:$F${RT0+9}"
UNIT="Inputs!$B$33"; TBR="Inputs!$B$59"; BOOST="Inputs!$B$60"  # unit scale, the Tempering base rate, the refill boost
BB_RNG=f"Inputs!$C${BT0}:$C${BT0+6}"; EXB_RNG=f"Inputs!$D${BT0}:$D${BT0+6}"

# ---------- EXT_Budget ----------
we=wb.create_sheet("EXT_Budget")
put(we,"A1","EXT budget: what actually multiplies Qi rate in each realm",TITLE)
hdr(we,3,["Realm","Best Meditation ground ×","Typical Talisman Qi ×","Cultivation method ×","Achievements earned (share of total)","Element match ×","Achievement ×","Computed EXT","Old doc EXT","Computed ÷ doc","EXT used in pacing"])
for i,(a,b,c,d,e) in enumerate(ext_in):
    r=4+i
    put(we,f"A{r}",f"=Inputs!C{RT0+i}",GREEN)
    put(we,f"B{r}",a,BLUE,"0.00"); put(we,f"C{r}",b,BLUE,"0.00"); put(we,f"D{r}",c,BLUE,"0.00"); put(we,f"E{r}",d,BLUE,"0.0%"); put(we,f"F{r}",e,BLUE,"0.00")
    put(we,f"G{r}",f"=1+E{r}*Inputs!$B$17",fmt="0.00")
    put(we,f"H{r}",f"=B{r}*C{r}*D{r}*G{r}*F{r}",fmt="0.00")
    put(we,f"I{r}",doc_ext[i],BLUE,"0.00")
    put(we,f"J{r}",f'=IF(I{r}="","",H{r}/I{r})',fmt="0.00")
    put(we,f"K{r}",f'=IF(Inputs!K{RT0+i}="",H{r},Inputs!K{RT0+i})',fmt="0.00")
put(we,"A15","Sources: grounds from content/15-Cultivation-Grounds (best site usable mid-realm); Talisman = typical rarity for the realm from 02-Systems §4 accessory ranges; method = 06-Techniques progression (assumed); achievements = assumed share of the +300% total earned by that realm; element match +10% from FE.")
we["A15"].alignment=Alignment(wrap_text=True); we.merge_cells("A15:K16"); we.row_dimensions[15].height=30
widths(we,{"A":10,"B":14,"C":14,"D":14,"E":16,"F":12,"G":13,"H":13,"I":11,"J":12,"K":14}); we.freeze_panes="B4"

# ---------- pacing sheet builder (Vessel Model v2) ----------
def pacing(name,title,count,baseref,rate_formula,keyfmt,dayref,daylabel):
    ws=wb.create_sheet(name); put(ws,"A1",title,TITLE)
    put(ws,"A2","Break as soon as current ≥ cost. Refill runs at the refill boost (Inputs B60, ×4) while the pool is below Max. Max has no cap: it grows only while the pool is full (25%, never boosted). After a gate, Max = max(Max, cap(next,1)/1.15).")
    hdr(ws,3,["Key","Idx","Level","Rate /s","Work","Cost (paid from current)","Max at start","Current at start","Refill h (÷ boost)","Growth h","Level h","Cum h at level start","Cum h at level end",daylabel,"Max at break","Current after spend"])
    r=4
    for idx in range(1,count+1):
        for L in range(1,10):
            first=(r==4)
            put(ws,f"A{r}",keyfmt(idx,L),GREEN)
            put(ws,f"B{r}",idx); put(ws,f"C{r}",L)
            put(ws,f"D{r}",rate_formula(r),fmt="#,##0.00")
            put(ws,f"E{r}",f"=INDEX({baseref},B{r})*{UNIT}*Inputs!$B$4^(C{r}-1)",fmt="0.00E+00")
            put(ws,f"F{r}",f"=IF(C{r}<9,Inputs!$B$7*Inputs!$B$8*E{r},Inputs!$B$9*Inputs!$B$8*INDEX({baseref},B{r})*{UNIT}*Inputs!$B$4^7)",fmt="0.00E+00")
            newbase=f"Inputs!$B$8*INDEX({baseref},B{r})*{UNIT}/Inputs!$B$4"
            put(ws,f"G{r}",f"={newbase}" if first else f"=IF(C{r}=1,MAX(O{r-1},{newbase}),O{r-1})",fmt="0.00E+00")
            put(ws,f"H{r}",f"=G{r}" if first else f"=P{r-1}",fmt="0.00E+00")
            put(ws,f"I{r}",f"=MAX(0,MIN(G{r},F{r})-H{r})/({BOOST}*D{r})/3600",fmt="0.000")
            put(ws,f"J{r}",f"=MAX(0,F{r}-G{r})/(Inputs!$B$6*D{r})/3600",fmt="0.000")
            put(ws,f"K{r}",f"=I{r}+J{r}",fmt="0.000")
            put(ws,f"L{r}",0 if first else f"=M{r-1}",fmt="#,##0.00")
            put(ws,f"M{r}",f"=L{r}+K{r}",fmt="#,##0.00")
            put(ws,f"N{r}",f"=L{r}*{dayref}",fmt="0.00")
            put(ws,f"O{r}",f"=MAX(G{r},F{r})",fmt="0.00E+00")
            put(ws,f"P{r}",f"=MAX(H{r},F{r})-F{r}",fmt="0.00E+00")
            r+=1
    widths(ws,{"A":22,"B":6,"C":7,"D":14,"E":12,"F":14,"G":12,"H":13,"I":10,"J":10,"K":10,"L":13,"M":13,"N":14,"O":13,"P":13}); ws.freeze_panes="D4"
    return r-1
qlast=pacing("Qi_Pacing","Qi pacing (Vessel Model v2, Meditate time, first life)",10,BASE_RNG,
    lambda r: f"=INDEX({RR_RNG},B{r})*{UNIT}*Inputs!$B$5^(C{r}-1)*INDEX(EXT_Budget!$K$4:$K$13,B{r})",
    lambda idx,L: f'=Inputs!$C${RT0-1+idx}&" {L}"',"Inputs!$B$20/Inputs!$B$29","First-life day (typical, no rebirth)")
blast=pacing("Body_Pacing","Body pacing (Vessel Model v2, Train time, first life)",7,BB_RNG,
    lambda r: f"={TBR}*{UNIT}*Inputs!$B$16^(B{r}-1)*Inputs!$B$5^(C{r}-1)*INDEX({EXB_RNG},B{r})",
    lambda idx,L: f'=Inputs!$B${BT0-1+idx}&" {L}"',"1/Inputs!$B$31","First-life day (typical)")
QKEY=f"Qi_Pacing!$A$4:$A${qlast}"; QCUM=f"Qi_Pacing!$L$4:$L${qlast}"
BKEY=f"Body_Pacing!$A$4:$A${blast}"; BCUM=f"Body_Pacing!$L$4:$L${blast}"
BIDX=f"Body_Pacing!$B$4:$B${blast}"; BLAY=f"Body_Pacing!$C$4:$C${blast}"

# ---------- Rebirth ----------
wr=wb.create_sheet("Rebirth"); put(wr,"A1","Rebirth: stacked gains, Karma, the route and first-reach days",TITLE)
put(wr,"A3","Qi realm gains (stacked)",BOLD,fill=SEC)
hdr(wr,4,["Realm","REALM_GAIN","Cumulative before","Gain at level 1","Gain at peak","Qi Karma (stacked)"])
for i in range(10):
    r=5+i
    put(wr,f"A{r}",f"=Inputs!C{RT0+i}",GREEN); put(wr,f"B{r}",f"=Inputs!I{RT0+i}",GREEN,"0.00")
    put(wr,f"C{r}",f"=C{r-1}+B{r-1}" if i else 0,fmt="0.00")
    put(wr,f"D{r}",f"=IF(B{r}=0,0,C{r}+B{r}*(0.5+0.5*1/9))",fmt="0.00"); put(wr,f"E{r}",f"=C{r}+B{r}",fmt="0.00")
    put(wr,f"F{r}",f"=F{r-1}+Inputs!J{RT0+i}" if i else f"=Inputs!J{RT0}",fmt="0")
put(wr,"A17","Body stage gains (stacked)",BOLD,fill=SEC)
hdr(wr,18,["Stage","STAGE_GAIN","Cumulative before","Gain at layer 1","Gain at peak","Body Karma (stacked)"])
for i in range(7):
    r=19+i
    put(wr,f"A{r}",f"=Inputs!B{BT0+i}",GREEN); put(wr,f"B{r}",f"=Inputs!E{BT0+i}",GREEN,"0.00")
    put(wr,f"C{r}",f"=C{r-1}+B{r-1}" if i else 0,fmt="0.00")
    put(wr,f"D{r}",f"=IF(B{r}=0,0,C{r}+B{r}*(0.5+0.5*1/9))",fmt="0.00"); put(wr,f"E{r}",f"=C{r}+B{r}",fmt="0.00")
    put(wr,f"F{r}",f"=F{r-1}+Inputs!F{BT0+i}" if i else f"=Inputs!F{BT0}",fmt="0")
put(wr,"A28","Recommended route (content/12-Rebirth). Edit the blue cells: lives 1–3 rebirth at that point (start of the level); life 4 is the final push.",BOLD,fill=SEC)
hdr(wr,29,["Life","Realm","Level","Kind","Realm idx","Qi × during life","Qi h to the point (life-1 basis)","Life Qi h","Cum Qi h at end",
"Typical: life days","Typical: end day","Fastest: life days","Fastest: end day",
"Typical: Body × during life","Typical: body at end","Typical: body gain","Fastest: Body × during life","Fastest: body at end","Fastest: body gain",
"Qi gain at rebirth","Karma (typical body)","Karma total (typical)"])
L0=30
OH="Inputs!$B$20"; TYP="Inputs!$B$29"; FST="Inputs!$B$30"; TTR="Inputs!$B$31"; FTR="Inputs!$B$32"
def bodyat(eq): return f'INDEX({BKEY},MATCH({eq},{BCUM},1))'
def bgain(eq): return (f"INDEX($C$19:$C$25,INDEX({BIDX},MATCH({eq},{BCUM},1)))+INDEX($B$19:$B$25,INDEX({BIDX},MATCH({eq},{BCUM},1)))"
                       f"*(0.5+0.5*INDEX({BLAY},MATCH({eq},{BCUM},1))/9)")
for i,(rq,lq,kind) in enumerate(route):
    r=L0+i; p=r-1
    put(wr,f"A{r}",i+1); put(wr,f"B{r}",rq,BLUE); put(wr,f"C{r}",lq,BLUE); put(wr,f"D{r}",kind)
    put(wr,f"E{r}",f"=MATCH(B{r},Inputs!$C${RT0}:$C${RT0+9},0)")
    put(wr,f"F{r}",f"=F{p}+T{p}" if i else 1,fmt="0.00")
    put(wr,f"G{r}",f'=INDEX({QCUM},MATCH(B{r}&" "&C{r},{QKEY},0))',fmt="#,##0.0")
    put(wr,f"H{r}",f"=G{r}/F{r}",fmt="#,##0.0")
    put(wr,f"I{r}",f"=I{p}+H{r}" if i else f"=H{r}",fmt="#,##0.0")
    put(wr,f"J{r}",f"=H{r}*{OH}/{TYP}",fmt="0.0"); put(wr,f"K{r}",f"=I{r}*{OH}/{TYP}",fmt="0.0")
    put(wr,f"L{r}",f"=H{r}*{OH}/{FST}",fmt="0.0"); put(wr,f"M{r}",f"=I{r}*{OH}/{FST}",fmt="0.0")
    put(wr,f"N{r}",f"=N{p}+P{p}" if i else 1,fmt="0.00")
    put(wr,f"O{r}","="+bodyat(f"J{r}*{TTR}*N{r}"))
    put(wr,f"P{r}",f'=IF(D{r}="Rebirth",'+bgain(f"J{r}*{TTR}*N{r}")+",0)",fmt="0.00")
    put(wr,f"Q{r}",f"=Q{p}+S{p}" if i else 1,fmt="0.00")
    put(wr,f"R{r}","="+bodyat(f"L{r}*{FTR}*Q{r}"))
    put(wr,f"S{r}",f'=IF(D{r}="Rebirth",'+bgain(f"L{r}*{FTR}*Q{r}")+",0)",fmt="0.00")
    put(wr,f"T{r}",f'=IF(D{r}="Rebirth",INDEX($C$5:$C$14,E{r})+INDEX($B$5:$B$14,E{r})*(0.5+0.5*C{r}/9),0)',fmt="0.00")
    put(wr,f"U{r}",f'=IF(D{r}="Rebirth",INDEX($F$5:$F$14,E{r})+INDEX($F$19:$F$25,INDEX({BIDX},MATCH(J{r}*{TTR}*N{r},{BCUM},1))),0)',fmt="0")
    put(wr,f"V{r}",f"=V{p}+U{r}" if i else f"=U{r}",fmt="0")
LL=L0+len(route)-1
put(wr,f"A{LL+1}","Life length = Qi hours to the rebirth point ÷ the life's Qi multiplier × the gate overhead ÷ the profile's Qi-equivalent Meditate hours per day. Body: Train hours × Body multiplier, read off Body_Pacing.")
M0=L0+len(route)+4
put(wr,f"A{M0-1}","First reach of each realm on the route",BOLD,fill=SEC)
hdr(wr,M0,["Realm","Idx","Life reached in","Qi × in that life","Qi h before that life","Qi h into the life","Typical day","Fastest day","Target typical","Target fastest","Status","Typical: body then","Fastest: body then"])
for k,i in enumerate(range(1,10)):  # QC..GA
    r=M0+1+k
    put(wr,f"A{r}",f"=Inputs!C{RT0+i}",GREEN); put(wr,f"B{r}",i+1)
    put(wr,f"C{r}",f'=COUNTIFS($E${L0}:$E${LL},"<"&B{r},$D${L0}:$D${LL},"Rebirth")+1')
    put(wr,f"D{r}",f"=INDEX($F${L0}:$F${LL},C{r})",fmt="0.00")
    put(wr,f"E{r}",f"=IF(C{r}=1,0,INDEX($I${L0}:$I${LL},C{r}-1))",fmt="#,##0.0")
    put(wr,f"F{r}",f'=INDEX({QCUM},MATCH(A{r}&" 1",{QKEY},0))/D{r}',fmt="#,##0.0")
    put(wr,f"G{r}",f"=(E{r}+F{r})*{OH}/{TYP}",fmt="0.00"); put(wr,f"H{r}",f"=(E{r}+F{r})*{OH}/{FST}",fmt="0.00")
    put(wr,f"I{r}",f"=Inputs!G{RT0+i}",GREEN,"0.00"); put(wr,f"J{r}",f"=Inputs!H{RT0+i}",GREEN,"0.00")
    if i>=8: put(wr,f"K{r}","info (M3 target, old BASE)")
    else: put(wr,f"K{r}",f'=IF(I{r}<0.5,"(first session)",IF(AND(ABS(G{r}/I{r}-1)<=0.15,ABS(H{r}/J{r}-1)<=0.15),"OK","Retune"))')
    put(wr,f"L{r}","="+bodyat(f"F{r}*{OH}/{TYP}*{TTR}*INDEX($N${L0}:$N${LL},C{r})"))
    put(wr,f"M{r}","="+bodyat(f"F{r}*{OH}/{FST}*{FTR}*INDEX($Q${L0}:$Q${LL},C{r})"))
MLAST=M0+9
widths(wr,{"A":14,"B":10,"C":12,"D":12,"E":12,"F":12,"G":16,"H":12,"I":12,"J":12,"K":14,"L":14,"M":14,"N":14,"O":16,"P":12,"Q":14,"R":16,"S":12,"T":12,"U":14,"V":14})
wr.freeze_panes="A5"

# ---------- Grounds_Economy ----------
wg=wb.create_sheet("Grounds_Economy"); put(wg,"A1","Spirit Stone income vs Cultivation Ground upkeep",TITLE)
hdr(wg,3,["Tier","Realms","Stones per hour (income)"])
tiers=[("T1","MO–QS",200),("T2","FE",2000),("T3","GC",15000),("T4","NS",100000),("T5","SF",None),("T6","VB",None),("T7","MA",None),("T8","GA 1–4",None),("T9","GA 5–9",None)]
for i,(t,rl,v) in enumerate(tiers):
    r=4+i; put(wg,f"A{r}",i+1,fmt='"T"0'); put(wg,f"B{r}",rl)
    put(wg,f"C{r}",v if v is not None else f"=C{r-1}*Inputs!$B$18",BLUE if v is not None else BLACK,"#,##0")
put(wg,"A13","T1–T4 income from 03-Economy (Spirit Stone Flow); T5+ extrapolated ×7 per tier.")
grounds=[("—","Humble Hut","Meditation",1.0,"MO 1",1,0),("—","Village Courtyard","Training",1.0,"QC 1",1,0)]
raw="""1|Bamboo Grove Hermitage|Meditation|1.10|MO 5|1|0
2|Pass Fort Drill Yard|Training|1.10|QC 7|1|0
3|Moonlit Lake Pavilion|Meditation|1.20|FE 1|2|0
4|Ember Hot Springs|Training|1.25|FE 4|2|0
5|Ruined Meditation Hall|Meditation|1.30|FE 8|2|0
6|Thunderstruck Summit|Training|1.35|GC 2|3|0
7|Venom-Steeped Pools|Training|1.45|GC 5|3|0
8|Glacial Cave of Stillness|Meditation|1.50|GC 8|3|0
9|Sunscorch Dunes|Training|1.60|NS 1|4|0
10|Yin Spirit Altar|Meditation|1.65|NS 4|4|0
11|Tidal Reef Platform|Training|1.75|NS 7|4|0
12|Cloud Sea Peak|Meditation|1.90|SF 1|5|70000
13|Volcano Crater Forge|Training|1.95|SF 4|5|84000
14|Primal Spirit Spring|Meditation|2.05|SF 7|5|98000
15|Void Rift Edge|Training|2.20|VB 1|6|500000
16|Starlight Observatory|Meditation|2.30|VB 4|6|590000
17|Demon-Slaying Wall|Training|2.45|VB 7|6|690000
18|Sword Intent Cliff|Meditation|2.60|MA 1|7|3500000
19|World Tree Roots|Training|2.70|MA 4|7|4100000
20|Dragon's Breath Chasm|Meditation|2.85|MA 7|7|4800000
21|Celestial Palace Courtyard|Training|3.00|GA 1|8|25000000
22|Phoenix Flame Altar|Meditation|3.20|GA 2|8|29000000
23|Tribulation Lightning Field|Training|3.35|GA 4|8|34000000
24|Nine Heavens Terrace|Meditation|3.60|GA 5|9|170000000
25|Chaos Crucible|Training|3.80|GA 6|9|200000000
26|Summit of Heaven|Both|4.50|GA 8|9|250000000"""
for line in raw.split("\n"):
    a=line.split("|"); grounds.append((a[0],a[1],a[2],float(a[3]),a[4],int(a[5]),int(a[6])))
hdr(wg,15,["Map #","Ground","Kind","Multiplier","Min realm","Tier","Upkeep/h (docs)","Income/h at tier","Upkeep share","Recommended upkeep/h","Check"])
for i,(m,n,k,mu,mr,t,up) in enumerate(grounds):
    r=16+i
    put(wg,f"A{r}",m); put(wg,f"B{r}",n); put(wg,f"C{r}",k); put(wg,f"D{r}",mu,BLUE,"0.00"); put(wg,f"E{r}",mr); put(wg,f"F{r}",t,BLUE,'"T"0')
    put(wg,f"G{r}",up,BLUE,"#,##0"); put(wg,f"H{r}",f"=INDEX($C$4:$C$12,F{r})",fmt="#,##0")
    put(wg,f"I{r}",f"=IFERROR(G{r}/H{r},0)",fmt="0.00%")
    put(wg,f"J{r}",f"=IF(G{r}>0,ROUND(H{r}*Inputs!$B$19,-2),0)",fmt="#,##0")
    put(wg,f"K{r}",f'=IF(G{r}=0,"—",IF(AND(I{r}>=0.1,I{r}<=0.15),"OK","Retune"))')
glast=16+len(grounds)-1
put(wg,f"A{glast+2}","Upkeep (docs) is from content/15-Cultivation-Grounds, set to 10% / 12% / 14–15% of tier income for the 1st/2nd/3rd ground of each tier. Tier is mapped from the ground's minimum realm.")
widths(wg,{"A":8,"B":28,"C":12,"D":11,"E":11,"F":7,"G":15,"H":16,"I":12,"J":18,"K":9}); wg.freeze_panes="C16"

# ---------- Checks ----------
wc=wb.create_sheet("Checks"); put(wc,"A1","Checks",TITLE)
put(wc,"A3","1. Realm reach days on the rebirth route vs targets (content/00-Registry §2)",BOLD,fill=SEC)
hdr(wc,4,["Realm","Life","Typical day","Target typical","Fastest day","Target fastest","Status"])
for k in range(9):
    r=5+k; s=M0+1+k
    put(wc,f"A{r}",f"=Rebirth!A{s}",GREEN); put(wc,f"B{r}",f"=Rebirth!C{s}",GREEN,"0")
    put(wc,f"C{r}",f"=Rebirth!G{s}",GREEN,"0.00"); put(wc,f"D{r}",f"=Rebirth!I{s}",GREEN,"0.00")
    put(wc,f"E{r}",f"=Rebirth!H{s}",GREEN,"0.00"); put(wc,f"F{r}",f"=Rebirth!J{s}",GREEN,"0.00")
    put(wc,f"G{r}",f"=Rebirth!K{s}",GREEN)
put(wc,"A14","Goal (2026-10-25 refill boost ×4, user chose faster; was ~40 / ~22): Void Breaking at ~day 23 for the typical player (21–25 OK) and ~day 12.5 for the fastest (11.5–13.5 OK).",BOLD)
vbrow=M0+1+6
put(wc,"A15","Fastest VB day"); put(wc,"B15",f"=Rebirth!H{vbrow}",fmt="0.0"); put(wc,"C15",'=IF(AND(B15>=11.5,B15<=13.5),"OK","Retune")')
put(wc,"A16","Typical VB day"); put(wc,"B16",f"=Rebirth!G{vbrow}",fmt="0.0"); put(wc,"C16",'=IF(AND(B16>=21,B16<=25),"OK","Retune")')
put(wc,"A17","Typical ÷ fastest (profile ratio)"); put(wc,"B17","=Inputs!B30/Inputs!B29",fmt="0.00"); put(wc,"C17","info")
put(wc,"A19","2. Body vs the Qi realm (body trails Qi by about one step)",BOLD,fill=SEC)
hdr(wc,20,["Moment","Typical body","Fastest body","Intended"])
body_rows=[("End of life 1 (GC peak)",f"=Rebirth!O{L0}",f"=Rebirth!R{L0}","Iron Bone done, Silver Marrow early"),
("End of life 2",f"=Rebirth!O{L0+1}",f"=Rebirth!R{L0+1}","Silver Marrow mid/late"),
("End of life 3 (NS peak)",f"=Rebirth!O{L0+2}",f"=Rebirth!R{L0+2}","Silver Marrow done"),
("Reach SF",f"=Rebirth!L{M0+1+5}",f"=Rebirth!M{M0+1+5}","Jade Flesh early"),
("Reach VB",f"=Rebirth!L{vbrow}",f"=Rebirth!M{vbrow}","Jade Flesh late / done"),
("Reach MA",f"=Rebirth!L{vbrow+1}",f"=Rebirth!M{vbrow+1}","Golden Body under way")]
for k,(m,a,b,c) in enumerate(body_rows):
    r=21+k; put(wc,f"A{r}",m); put(wc,f"B{r}",a,GREEN); put(wc,f"C{r}",b,GREEN); put(wc,f"D{r}",c)
put(wc,"A28","3. EXT sanity (computed multipliers vs old doc assumption, MO–NS)",BOLD,fill=SEC)
hdr(wc,29,["Realm","Old doc EXT","Computed EXT","Ratio","Status"])
for i in range(6):
    r=30+i
    put(wc,f"A{r}",f"=EXT_Budget!A{4+i}",GREEN); put(wc,f"B{r}",f"=EXT_Budget!I{4+i}",GREEN,"0.00"); put(wc,f"C{r}",f"=EXT_Budget!H{4+i}",GREEN,"0.00")
    put(wc,f"D{r}",f"=C{r}/B{r}",fmt="0.00"); put(wc,f"E{r}",f'=IF(AND(D{r}>=0.8,D{r}<=1.25),"OK","Check")')
put(wc,"A37","4. Other checks",BOLD,fill=SEC)
hdr(wc,38,["Check","Value","Target","Status"])
other=[("Meditation hours to reach FE (first session)",f'=INDEX({QCUM},MATCH("FE 1",{QKEY},0))',"≤ 0.5 h (2026-10-25 boost; was ≤ 1 h)",'=IF(B39<=0.5,"OK","Retune")',"0.00"),
("Meditation hours to reach GC (day 1)",f'=INDEX({QCUM},MATCH("GC 1",{QKEY},0))',"≤ 3 h (2026-10-25 boost; was ≤ 6 h)",'=IF(B40<=3,"OK","Retune")',"0.00"),
("Grounds with upkeep outside 10–15% of income",f'=COUNTIF(Grounds_Economy!$K$16:$K${glast},"Retune")',"0",'=IF(B41=0,"OK","Retune")',"0"),
("Karma total after life 2 (typical)",f"=Rebirth!V{L0+1}","≥ 10",'=IF(B42>=10,"OK","Check")',"0"),
("Achievement Qi × at full completion","=1+Inputs!B17","info (decision #62)","info","0.00"),
("First life only (no rebirth): typical day to reach VB",f'=INDEX({QCUM},MATCH("VB 1",{QKEY},0))*Inputs!B20/Inputs!B29',"info: why rebirth matters","info","0")]
for i,(l,f,t,s,fmt) in enumerate(other):
    r=39+i; put(wc,f"A{r}",l); put(wc,f"B{r}",f,fmt=fmt); put(wc,f"C{r}",t); put(wc,f"D{r}",s)
widths(wc,{"A":50,"B":18,"C":18,"D":30,"E":16,"F":16,"G":24})
for ws_,rng in [(wc,"G5:G13"),(wc,"C15:C16"),(wc,"E30:E35"),(wc,"D39:D44"),(wg,f"K16:K{glast}"),(wr,f"K{M0+1}:K{MLAST}")]:
    ws_.conditional_formatting.add(rng,FormulaRule(formula=[f'ISNUMBER(SEARCH("OK",{rng.split(":")[0]}))'],fill=OKF))
    ws_.conditional_formatting.add(rng,FormulaRule(formula=[f'OR(ISNUMBER(SEARCH("Retune",{rng.split(":")[0]})),ISNUMBER(SEARCH("Check",{rng.split(":")[0]})))'],fill=BADF))
for s in wb.worksheets:
    for row in s.iter_rows():
        for c in row:
            if c.value is not None and (c.font is None or c.font.name!="Arial"):
                c.font=Font(name="Arial",bold=c.font.bold if c.font else False,color=c.font.color if c.font else None)
wb.calculation.fullCalcOnLoad=True
wb.save(OUT); print("saved",OUT)
