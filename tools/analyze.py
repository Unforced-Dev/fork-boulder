"""Rank laws from result files under many score weightings.  analyze.py results/a.json [b.json ...]"""
import json,sys,random,collections as C
R=[s for f in sys.argv[1:] for s in json.load(open(f))]
laws=sorted({s['law'] for s in R}); by=C.defaultdict(dict)
for s in R: by[(s['world'],s['seed'],tuple(s['villains']))][s['law']]=s
full=[c for c in by.values() if len(c)==len(laws)]; n=len(full)
def sc(s,w):
    a,b,c,d,surv=w; q=a*s['wellbeing']+b*s['floor']+c*s['freedom']*s['wellbeing']/.7-d*min(s['displaced'],.2)
    return (s['years']/100)**surv*(.35+.65*max(0,min(1,(q-.45)/.45)))
print(f'{n} complete matchups, {len(R)} runs'); std=(.45,.35,.20,1.5,1)
print(f"{'law':11}{'score':>6}{'surv%':>7}{'best%':>7}{'years':>7}{'well':>6}{'floor':>6}{'free':>6}{'trust':>6}{'unemp':>6}{'thin%':>6}  ends")
rows=[]
for l in laws:
    S=[c[l] for c in full]; m=lambda k:sum(s[k] for s in S)/n
    e=C.Counter(s['end'] for s in S if s['end']!='Alive'); best=sum(max(c,key=lambda k:sc(c[k],std))==l for c in full)/n
    rows.append((m('score'),f"{l:11}{m('score'):6.1f}{100*sum(s['end']=='Alive' for s in S)/n:7.0f}{100*best:7.0f}{m('years'):7.0f}{m('wellbeing'):6.2f}{m('floor'):6.2f}{m('freedom'):6.2f}{m('trust'):6.2f}{m('unemp'):6.2f}{100*m('hollow'):6.0f}  {dict(e)}"))
for r in sorted(rows,reverse=True): print(r[1])
rnd=random.Random(1); win=C.Counter(); top3=C.Counter(); N=2000
for _ in range(N):
    x=[rnd.expovariate(1) for _ in range(3)]; t=sum(x); w=(x[0]/t,x[1]/t,x[2]/t,rnd.uniform(0,3),rnd.uniform(.3,2)); o=sorted(laws,key=lambda l:-sum(sc(c[l],w) for c in full)); win[o[0]]+=1; [top3.update([k]) for k in o[:3]]
print('first place across 2000 random scoring rules:',{k:f'{100*v/N:.0f}%' for k,v in win.most_common()}); print('top three:',{k:f'{100*v/N:.0f}%' for k,v in top3.most_common()})
