# Draws the pictures in this folder. Run from the repo root: python3 docs/images/draw.py
from html import escape as h
INK,MUT,BG,LINE="#1F2937","#5B6472","#FBF9F5","#C9C3B8"
P,A,M=("#B4501A","#FBE9DD"),("#1F5FA8","#E2ECF8"),("#2C7354","#E0F0E8")
F="-apple-system,'Segoe UI',Helvetica,Arial,sans-serif"; MO="ui-monospace,Menlo,Consolas,monospace"
def t(x,y,s,z=26,c=INK,w=400,a="start",f=F): return f'<text x="{x}" y="{y}" font-family="{f}" font-size="{z}" fill="{c}" font-weight="{w}" text-anchor="{a}">{h(s)}</text>'
def b(x,y,w,hh,fill="#fff",st=LINE,r=16,sw=2,d=""): return f'<rect x="{x}" y="{y}" width="{w}" height="{hh}" rx="{r}" fill="{fill}" stroke="{st}" stroke-width="{sw}" {d}/>'
def ar(d,c=INK,dash=""): return f'<path d="{d}" fill="none" stroke="{c}" stroke-width="4" marker-end="url(#{"r" if c!=INK else "k"})" {dash}/>'
def pill(x,y,w,s,col): return b(x,y,w,42,col[1],col[1],21)+t(x+w/2,y+29,s,22,col[0],700,"middle")
def save(n,H,title,body):
    mk=lambda i,c:f'<marker id="{i}" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="5" markerHeight="5" orient="auto"><path d="M0 0L10 5L0 10z" fill="{c}"/></marker>'
    open(f"docs/images/{n}.svg","w").write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 {H}" role="img" aria-label="{h(title)}"><defs>{mk("k",INK)}{mk("r",P[0])}</defs><rect width="1600" height="{H}" fill="{BG}"/>{t(60,84,title,44,INK,700)}{"".join(body)}</svg>\n')
# 1 system
o=[];S=[("Ticket",["What, why,","done when"],"People decide",P,"ticket skill"),("Spec",["Only if a wrong","turn is costly"],"People + agents",P,"spec template"),("Build",["Agents decide","how"],"Agents",A,"any agent"),("Verify",["Evidence, not","“should work”"],"Fresh eyes",A,"verify skill"),("Release",["Staging, then","production"],"Person approves",P,"make push + CI/CD")]
for i,(n,d,who,c,tool) in enumerate(S):
    x=60+i*304; o+=[b(x,130,264,310),b(x,130,264,10,c[0],c[0],5),t(x+24,196,n,38,INK,700),t(x+24,244,d[0],26,MUT),t(x+24,278,d[1],26,MUT),pill(x+20,310,224,who,c),t(x+24,404,tool,21,INK,400,"start",MO)]
    if i<4:o.append(ar(f"M{x+268} 285H{x+298}"))
o+=[ar("M1408 444V560H1150"),b(780,500,364,120),t(804,548,"Measure",32,INK,700),t(804,590,"Where does it wait? make flow",22,MUT),ar("M776 560H590"),b(220,500,364,120),t(244,548,"Learn",32,INK,700),t(244,590,"Fix one thing. retro skill",22,MUT),ar("M216 560H192V448")]
for i,(n,d) in enumerate([("Ticket system","who has what"),("Repo","specs and docs"),("Skills + Makefile","how we work"),("Pipeline","the only way out")]):
    x=60+i*374;o+=[b(x,690,358,104,"#F1EDE5","#F1EDE5"),t(x+24,734,n,27,INK,700),t(x+24,770,d,24,MUT)]
o.append(t(60,670,"What holds it together",26,MUT,600))
save("system",840,"Ways of working with agents and people",o)
# 2 codify
o=[]
for x,c,n,sub,ls in [(60,M,"Makefile: the steps","One right answer",["make plate","make ticket","make push","make daily","make flow"]),(1000,A,"Skills: the judgment","It depends",["What makes a good ticket?","What counts as proof?","What belongs in the note?","What should we fix next?"])]:
    o+=[b(x,130,540,470),b(x,130,540,10,c[0],c[0],5),t(x+32,200,n,36,INK,700),t(x+32,244,sub,26,MUT)]
    for i,l in enumerate(ls):o.append(t(x+32,312+i*(56 if x==60 else 68),l,27,c[0],600,"start",MO if x==60 else F))
o+=[ar("M992 365H608"),t(800,345,"the skill calls the command",26,INK,600,"middle"),b(60,650,1480,110,"#F1EDE5","#F1EDE5"),t(800,696,"Both live in the repo. People, Claude and Codex all use the same files.",28,INK,700,"middle"),t(800,736,"To change how the team works, open a pull request.",26,MUT,400,"middle")]
save("skills-and-makefile",810,"Put the agreement where the work happens",o)
# 3 release
o=[]
for i,(n,d) in enumerate([("Branch",["A person or an","agent builds it"]),("Main",["Checks passed,","change reviewed"]),("Staging",["Verify again on","the real thing"]),("Production",["Watch errors","and customers"])]):
    x=60+i*400;o+=[b(x,160,280,180),t(x+26,216,n,36,INK,700),t(x+26,262,d[0],26,MUT),t(x+26,296,d[1],26,MUT)]
    if i<3:
        c=P if i==2 else M;l=["CI checks","Deploys","Approval"][i]
        o+=[ar(f"M{x+286} 250H{x+392}"),t(x+340,226,l,22,c[0],700,"middle")]
o+=[ar("M1400 344V410H1150",P[0],'stroke-dasharray="12 10"'),t(1275,396,"Trouble? Roll back",22,P[0],700,"middle"),b(860,380,284,60,"#fff",P[0],14),t(1002,419,"Last good version",26,INK,700,"middle")]
for x,c,n,ls in [(60,A,"Agents can",["Open the pull request and fix failing checks","Verify staging and draft release notes","Watch the logs after a release"]),(820,P,"Agents cannot",["Skip a check","Approve their own work","Hold the production credentials"])]:
    o+=[b(x,480,720,230,c[1],c[1]),t(x+32,532,n,32,c[0],700)]
    for i,l in enumerate(ls):o.append(t(x+32,582+i*44,("✓  " if x==60 else "✕  ")+l,27))
save("release-path",760,"One path to production, for people and agents",o)
