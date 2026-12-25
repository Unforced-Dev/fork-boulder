"""The union against its parents: same worlds, same seeds, same villains. Bootstrap over worlds."""
import json,random,collections as C
random.seed(1); m=lambda v:sum(v)/len(v)
R1=json.load(open('results/duel_all13.json')); R2=json.load(open('results/duel_brutal.json'))
K={'calm':lambda s:not s['villains'],'one villain at a time':lambda s:len(s['villains'])==1,'all 13':lambda s:len(s['villains'])==13}
for title,R in (('finale conditions, worlds 501-548',R1),('brutal: 2.5x disasters, 10x villain money, worlds 549-580',R2)):
    print('\n'+title,len(R),'centuries, script errors:',{l:sum(len(s['errors']) for s in R if s['law']==l) for l in ('union','georgia','commons')})
    for k,f in K.items():
        by=C.defaultdict(lambda:C.defaultdict(list))
        for s in R:
            if f(s): by[s['world']][s['law']].append(s)
        print(' ',k)
        for l in ('union','georgia','commons'):
            S=[s for w in by.values() for s in w[l]]
            print(f"    {l:8} {m([s['score'] for s in S]):5.1f} survive {100*m([s['end']=='Alive' for s in S]):3.0f}% "+' '.join(f"{q} {m([s[q] for s in S]):.2f}" for q in ('wellbeing','floor','freedom','trust','unemp')),dict(C.Counter(s['end'] for s in S if s['end']!='Alive')))
        for p in ('georgia','commons'):
            d=[m([s['score'] for s in w['union']])-m([s['score'] for s in w[p]]) for w in by.values()]; b=sorted(m(random.choices(d,k=len(d))) for _ in range(5000))
            print(f"    union-{p} {m(d):+.2f} [{b[125]:+.2f}, {b[4875]:+.2f}] ahead in {sum(x>0 for x in d)}/{len(d)} worlds")
