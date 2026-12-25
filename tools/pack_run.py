"""hist.json -> compact run file for the page.  pack_run.py hist out title villainlabel frac"""
import json,sys,collections
h=json.load(open(sys.argv[1])); frac=float(sys.argv[5]); K='pop wb floor free trust grief rent burden unemp vac crime treas debt capture homeless displaced homes'.split()
rows=h['rows'][::3]; rd=lambda v:float(f'{v:.4g}'); cols={k:[rd(r[k]) for r in rows] for k in K}; cols['m']=[r['m'] for r in rows]
lv={n:[rd(r['levers'][i]) for r in h['rows'][::12]] for i,n in enumerate(h['levers'])}
new=collections.Counter((e[0]//12*12,e[1]) for e in h['new'])
NAME=dict(tax_income='income tax',tax_top='top income tax',tax_wealth='wealth tax',tax_property='building tax',tax_land='land tax',tax_sales='sales tax',tax_payroll='payroll tax',tax_profit='profit tax',tax_vacant='empty-home tax',safety='police and fire budget',mitigation='fire and flood defence',education='school budget',health='health budget',housing='public housing budget',infra='infrastructure budget',courts='courts and press budget',ubi='basic income',welfare='minimum income',rent_cap='rent cap',upzone='building allowance',inclusion='affordable-unit share',min_wage='minimum wage',immigration='openness of the border',own_cap='landlord size limit',surveil='surveillance')
import re
def human(t):
    t=re.sub(r'(\d+\.\d{3,})(M?)',lambda m:(f'${float(m[1]):.0f}M' if m[2] else f'{float(m[1]):.2f}'),t)
    t=re.sub(r'\w+(?= [\d.]+ → )',lambda m:NAME.get(m[0],m[0].replace('_',' ')),t)
    w=t.rstrip().split(' ')
    if len(w)>=5 and w[-2]=='to' and w[-3] in NAME:
        k=w[-3];v=float(w[-1]); x=f'{v*100:.0f}%' if k.startswith('tax') or k in('inclusion','upzone','immigration','surveil') else (f'{v*100:.0f}% a year' if v<.995 else 'no limit') if k=='rent_cap' else (f'{v*10:.1f}% of homes' if v<.995 else 'no limit') if k=='own_cap' else f'${v:.0f}'+('/hour' if k=='min_wage' else ' a month each')
        who=' '.join(w[:-4]); who='The people' if who=='people' else 'The '+who.replace('_',' '); return f'{who} {w[-4]} the {NAME[k]} to {x}'
    return t
seen=collections.Counter(); ev=[]
for e in h['events']:
    seen[e['k'],e['m']//60]+=1
    if e['k'] in('law','villain') and seen[e['k'],e['m']//60]>7: continue
    ev.append([e['m'],e['k'],human(e['t'])])
lost=sorted({(e[0],e[1],e[2]) for e in h['lost']})
bio={k:v for k,v in list(h['bio'].items())[:400]}
s=h['summary']; json.dump(dict(title=sys.argv[3],villain=sys.argv[4],end=s['end'],years=s['years'],score=round(s['score'],1),cols=cols,levers=lv,events=ev,new=[[m,b,round(n/frac,1)] for (m,b),n in sorted(new.items())],lost=lost,blocks=[[[int(b[0]),round(b[1],3),round(b[2],3),round(b[3],3)] for b in y] for y in h['blocks']],bio=bio),open(sys.argv[2],'w'),separators=(',',':'))
