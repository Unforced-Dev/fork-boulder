"""Real aggregates -> synthetic Boulder. No real person, business name or address leaves this script.
Every household is a PUMS record reweighted to its block group (iterative proportional updating), then put in a real building."""
import numpy as np, pandas as pd, pyarrow.parquet as pq, shapely, json, os, math, shapefile
from shapely import wkb, STRtree
from shapely.geometry import shape
from PIL import Image
from scipy.spatial import cKDTree
R='data/raw'; rng=np.random.default_rng(1859)
LON0,LAT0=-105.27,40.015; KX=111320*math.cos(math.radians(LAT0)); KY=110990
def proj(g): return shapely.transform(g,lambda a:np.c_[(a[:,0]-LON0)*KX,(a[:,1]-LAT0)*KY])
# ---------- terrain
Z=13; tiles={}
for f in os.listdir(R):
    if f.startswith('t_13'):
        _,_,x,y=f[:-4].split('_'); a=np.asarray(Image.open(f'{R}/{f}').convert('RGB')).astype(float)
        tiles[int(x),int(y)]=a[...,0]*256+a[...,1]+a[...,2]/256-32768
x0=min(k[0] for k in tiles);y0=min(k[1] for k in tiles);nx=max(k[0] for k in tiles)-x0+1;ny=max(k[1] for k in tiles)-y0+1
DEM=np.zeros((ny*256,nx*256))
for (x,y),a in tiles.items(): DEM[(y-y0)*256:(y-y0+1)*256,(x-x0)*256:(x-x0+1)*256]=a
def elev(x,y):
    lon=np.asarray(x)/KX+LON0; lat=np.radians(np.asarray(y)/KY+LAT0); n=2**Z*256
    px=(lon+180)/360*n-x0*256; py=(1-np.arcsinh(np.tan(lat))/math.pi)/2*n-y0*256
    return DEM[np.clip(py.astype(int),0,DEM.shape[0]-1),np.clip(px.astype(int),0,DEM.shape[1]-1)]
# ---------- boundary, block groups
div=pq.read_table(f'{R}/division_area.parquet').to_pandas()
city=proj(wkb.loads(next(r.geometry for r in div.itertuples() if r.names['primary']=='Boulder' and r.subtype=='locality')))
sh=shapefile.Reader(f'{R}/dl/tl_2024_08_bg.zip')
BG=[(r.record['GEOID'],proj(shape(r.shape.__geo_interface__))) for r in sh.iterShapeRecords() if r.record['COUNTYFP']=='013']
# ---------- buildings
b=pq.read_table(f'{R}/building.parquet').to_pandas()
g=np.array([proj(wkb.loads(x)) for x in b.geometry]); b['g']=g
c=shapely.centroid(g); b['x']=shapely.get_x(c); b['y']=shapely.get_y(c); b['area']=shapely.area(g)
b=b[shapely.contains_xy(city,b.x,b.y)&(b.area>12)].reset_index(drop=True)
tr=STRtree([p for _,p in BG]); q=tr.query(shapely.points(b.x,b.y),predicate='within'); b['bg']=-1; b.loc[q[0],'bg']=q[1]
b=b[b.bg>=0].reset_index(drop=True)
geoid=np.array([k for k,_ in BG])
def acs(t):
    d=pd.read_csv(f'{R}/acs/{t}.dat',sep='|',index_col=0); d=d[[k for k in d if '_E' in k]]; d.columns=[int(k.split('_E')[1]) for k in d]; return d
def bgt(t): d=acs(t); d=d[d.index.str.startswith('15')]; d.index=d.index.str[9:]; return d.reindex(geoid).fillna(0).clip(lower=0)
A={t:bgt(t) for t in 'b01001 b19001 b25003 b25002 b11016 b25024'.split()}
place=lambda t:acs(t).loc['1600000US0807850']
# land use
lu=pq.read_table(f'{R}/land_use.parquet').to_pandas(); lg=[proj(wkb.loads(x)) for x in lu.geometry]
keep=[i for i,z in enumerate(lg) if z.geom_type.endswith('Polygon')]; t2=STRtree([lg[i] for i in keep]); lcls=lu['class'].fillna('').values[keep]
qq=t2.query(shapely.points(b.x,b.y),predicate='within'); lus=[set() for _ in range(len(b))]
for i,j in zip(*qq): lus[i].add(lcls[j])
has=lambda *k:np.array([bool(s&set(k)) for s in lus])
pl=pq.read_table(f'{R}/place.parquet').to_pandas(); pg=[proj(wkb.loads(x)) for x in pl.geometry]
pl['x']=[p.x for p in pg]; pl['y']=[p.y for p in pg]; pl=pl[shapely.contains_xy(city,pl.x,pl.y)&(pl.confidence>.4)].reset_index(drop=True)
bt=STRtree(b.g.values); nb,d=bt.query_nearest(shapely.points(pl.x,pl.y),return_distance=True,all_matches=False); pl['b']=-1; pl.loc[nb[0],'b']=np.where(d<30,nb[1],-1)
npl=np.bincount(pl.b[pl.b>=0],minlength=len(b))
st=b.subtype.fillna('').values; cl=b['class'].fillna('').values; ar=b.area.values
h=b.height.values.astype(float); nf=b.num_floors.values.astype(float)
campus=has('university','college')
use=np.full(len(b),'out',dtype=object)
use[(ar>=55)&(ar<=480)]='house'; use[(ar>480)]='com'
use[has('residential')&(ar>330)&(npl<4)]='apt'
use[np.isin(st,['commercial','industrial','education','civic','religious','medical','entertainment','service','transportation','agricultural'])]='com'
use[has('commercial','retail','industrial')&(ar>90)&(st!='residential')]='com'
use[campus&(ar>250)]='campus'
use[np.isin(cl,['house','detached','semidetached_house','static_caravan'])]='house'; use[np.isin(cl,['apartments','terrace'])|((cl=='residential')&(ar>330))]='apt'
use[(use=='house')&(ar>480)&(cl!='detached')&(cl!='house')]='apt'
use[(cl=='dormitory')]='dorm'; use[np.isin(st,['outbuilding'])|np.isin(cl,['garage','garages','shed','roof','carport'])]='out'
use[(use=='house')&(ar<45)&(cl!='static_caravan')]='out'
fl=np.where(~np.isnan(nf),nf,np.where(~np.isnan(h),np.maximum(1,np.round(h/3.3)),np.where(use=='apt',2.6,np.where(np.isin(use,['campus','dorm']),3,np.where(use=='com',1.7,1.5)))))
h=np.where(np.isnan(h),np.where(use=='out',2.8,fl*3.3+rng.normal(0,.4,len(b))),h)
b['use']=use; b['h']=h; b['fl']=fl
z=elev(b.x,b.y); b['z']=z
slope=np.hypot(elev(b.x+60,b.y)-elev(b.x-60,b.y),elev(b.x,b.y+60)-elev(b.x,b.y-60))/120
w=pq.read_table(f'{R}/water.parquet').to_pandas(); ws=[(proj(wkb.loads(x)),k) for x,k in zip(w.geometry,w['class']) if k in('river','stream','canal','drain','ditch')]
wl=[k for k,c in ws if c in('river','stream') and k.geom_type.endswith('LineString')]
pts=np.concatenate([shapely.get_coordinates(shapely.segmentize(k,20)) for k in wl]); dw,iw=cKDTree(pts).query(np.c_[b.x,b.y]); dz=z-elev(pts[iw,0],pts[iw,1])
b['flood']=np.clip(np.exp(-dw/140)*np.exp(-np.maximum(dz,0)/2.2),0,1).round(3)
# wildfire: west edge, slope, and height above town
b['fire']=np.clip(1/(1+np.exp((b.x+1100)/450))*.75+np.clip(slope*2.2,0,.5),0,1).round(3)
# ---------- housing units per building
cityHU=place('b25002')[1]; hu=A['b25002'][1].values.copy(); units=np.zeros(len(b),int)
nres=np.bincount(b.bg[np.isin(use,['house','apt'])],minlength=len(BG))
# share of a block group inside the city = its address-like buildings inside / all (approx by area of overlap where few buildings)
allb=pq.read_table(f'{R}/building.parquet',columns=['geometry']).column(0).to_pylist()
ac=shapely.centroid(np.array([wkb.loads(x) for x in allb])); ax=(shapely.get_x(ac)-LON0)*KX; ay=(shapely.get_y(ac)-LAT0)*KY
qa=tr.query(shapely.points(ax,ay),predicate='within'); tot=np.bincount(qa[1],minlength=len(BG)); inn=np.bincount(b.bg,minlength=len(BG))
share=np.where(tot>0,inn/np.maximum(tot,1),0); share[share>.93]=1; share[share<.04]=0; share[nres<5]=0
# buildings outside the download box are uncounted, so cut block groups whose centre is outside town
for i,(k,p) in enumerate(BG):
    if share[i]>0: share[i]=min(share[i],p.intersection(city).area/p.area*1.6)
hu=hu*share; print('block groups',(hu>0).sum(),'raw HU',hu.sum(),'target',cityHU); hu=hu*cityHU/hu.sum()
fa=ar*fl
for i in np.where(hu>0)[0]:
    H=np.where((b.bg==i)&(use=='house'))[0]; M=np.where((b.bg==i)&(use=='apt'))[0]; T=int(round(hu[i])); s=A['b25024'].iloc[i]
    single=int(round(T*(s[2]+s[3]+s[10])/max(s[1],1)))
    if len(M)==0: single=T
    if len(H)>single*1.03: H=H[np.argsort(-ar[H])[:max(single,1)]]
    units[H]=1; rest=T-len(H)
    if rest>0:
        P=M if len(M) else H; v=fa[P]/fa[P].sum()*rest; u=np.floor(v).astype(int); k=rest-u.sum(); u[np.argsort(-(v-u))[:k]]+=1; units[P]+=u
b['units']=units; print('units',units.sum(),'in',(units>0).sum(),'buildings; max',units.max())
# ---------- people
H=pd.read_csv(f'{R}/dl/psam_h08.csv',usecols='SERIALNO PUMA WGTP NP TYPEHUGQ BLD TEN GRNTP VALP HINCP ADJINC ADJHSG MV BDSP SMOCP MRGP VEH'.split(),low_memory=False)
P=pd.read_csv(f'{R}/dl/psam_p08.csv',usecols='SERIALNO PUMA PWGTP AGEP SEX SCHL ESR PINCP WAGP SEMP SCHG NAICSP INTP SSP RETP RELSHIPP'.split(),low_memory=False)
tp=pd.read_csv(f'{R}/dl/2020_Census_Tract_to_2020_PUMA.txt',dtype=str,encoding='utf-8-sig'); tp=tp[(tp.STATEFP=='08')&(tp.COUNTYFP=='013')].set_index('TRACTCE').PUMA5CE
pc=pd.Series({k:tp.get(geoid[k][5:11]) for k in np.where(hu>0)[0]}); print('PUMAs',pc.value_counts().to_dict())
H=H[H.PUMA.isin([501,502])]; main=int(pc.value_counts().index[0])
hh=H[(H.TYPEHUGQ==1)&(H.NP>0)&H.TEN.notna()].copy(); f=hh.ADJINC/1e6; hh['inc']=(hh.HINCP*f).clip(lower=0); hh['w0']=np.where(hh.PUMA==main,1.,.35)*hh.WGTP.clip(lower=1)
sec=lambda n:(lambda k: 0 if k[:2] in('51','54','55') else 1 if k[:2]=='92' else 2 if k[:2]=='61' else 3 if k[:2]=='62' else 4 if k[:2] in('21','22','31','32','33','3M','42','48','49') else 5 if k[:2] in('44','45','4M','71','72') else 6 if k[:2] in('52','53','56') else 7)(str(n)) if isinstance(n,str) else 7
P=P[P.SERIALNO.isin(H.SERIALNO)].copy(); P['sec']=P.NAICSP.map(sec); P=P.merge(H[['SERIALNO','ADJINC']],on='SERIALNO'); 
for k in('PINCP','WAGP','SEMP'): P[k]=(P[k].fillna(0)*P.ADJINC/1e6)
P['emp']=P.ESR.isin([1,2,4,5]); P['ag']=np.digitize(P.AGEP,[18,25,35,55,65]); grp=dict(tuple(P.groupby('SERIALNO')))
ib=np.digitize(hh.inc,[10e3,15e3,20e3,25e3,30e3,35e3,40e3,45e3,50e3,60e3,75e3,100e3,125e3,150e3,200e3]); own=hh.TEN.isin([1,2]).values; sz=np.minimum(hh.NP,5).astype(int).values
AG=np.array([np.bincount(grp[s].ag,minlength=6) for s in hh.SERIALNO]); mult=(~hh.BLD.isin([1,2,3])).values
cols=[ib==k for k in range(16)]+[own,~own]+[sz==k for k in range(1,6)]+[AG[:,k] for k in range(6)]; C=np.array(cols,float).T; nz=[np.where(C[:,k]>0)[0] for k in range(C.shape[1])]
occ_target=place('b25002')[2]; occ=A['b25002'][2].values*share; occ=occ*occ_target/occ.sum()
people=[];house=[];unitlist={}
bi=np.repeat(np.arange(len(b)),units)
S=hh.reset_index(drop=True); 
def persons(serial,hid):
    for r in grp[serial].itertuples():
        e=0 if pd.isna(r.SCHL) else 0 if r.SCHL<16 else 1 if r.SCHL<20 else 2 if r.SCHL<=21 else 3
        stu=(not pd.isna(r.SCHG)) and r.SCHG>=15
        people.append((hid,int(r.AGEP),int(r.SEX),e,int(bool(r.emp)),int(stu),int(r.sec),int(max(r.WAGP+r.SEMP,0)),int(max(r.PINCP-r.WAGP-r.SEMP,0))))
for i in np.where(occ>0)[0]:
    n=int(round(occ[i])); U=np.where(bi==np.arange(len(b))[:,None],1,0) if False else np.where(b.bg.values[bi]==i)[0]; n=min(n,len(U))
    if n==0: continue
    a=A['b19001'].iloc[i]; t=[a[k] for k in range(2,18)]; o=A['b25003'].iloc[i]; t+=[o[2],o[3]]
    s=A['b11016'].iloc[i]; t+=[s[10],s[3]+s[11],s[4]+s[12],s[5]+s[13],s[6]+s[7]+s[8]+s[14]+s[15]+s[16]]
    m=A['b01001'].iloc[i]; F=lambda r:sum(m[k]+m[k+24] for k in r); ages=[F(range(3,7)),F(range(7,11)),F(range(11,13)),F(range(13,17)),F(range(17,20)),F(range(20,26))]
    t=np.array(t,float); H0=max(o[1],1); t=t/H0; ages=np.array(ages)/H0
    gq=max(0,ages.sum()-sum(k*v for k,v in zip([1,2,3,4,5.6],t[18:23]))); ages[1]=max(ages[1]-gq,.02)     # students in dorms are added separately
    T=np.r_[np.maximum(t,2e-4),np.maximum(ages,.01)]*n; w=S.w0.values.copy(); w*=n/w.sum()
    for _ in range(60):
        for k,z_ in enumerate(nz): w[z_]*=np.clip(T[k]/max(w[z_]@C[z_,k],1e-9),.2,5)
    w*=n/w.sum(); cw=np.cumsum(w[p_:=rng.permutation(len(w))]); pick=p_[np.minimum(np.searchsorted(cw,(np.arange(n)+rng.random())*cw[-1]/n),len(w)-1)]
    multi=units[bi[U]]>1; Um=list(rng.permutation(U[multi]));Us=list(rng.permutation(U[~multi]))
    # richer households get bigger / higher places within each structure type
    Us.sort(key=lambda u:ar[bi[u]]*rng.lognormal(0,.35)); pick=sorted(pick,key=lambda k:S.inc.values[k]*rng.lognormal(0,.4)*(1+.6*own[k]))
    for k in reversed(pick):
        pool=(Um if (mult[k] and Um) or not Us else Us); u=pool.pop(); r=S.iloc[k]; hid=len(house)
        house.append((int(bi[u]),int(own[k]),int(r.GRNTP) if r.GRNTP==r.GRNTP else 0,int(r.VALP) if r.VALP==r.VALP else 0,int(r.MRGP) if r.MRGP==r.MRGP else 0,int(r.MV) if r.MV==r.MV else 4,int(r.BDSP) if r.BDSP==r.BDSP else 1))
        persons(r.SERIALNO,hid)
nhp=len(people)
# group quarters -> dorms
gqn=int(place('b26001')[1]); G=H[H.TYPEHUGQ==3].merge(P[['SERIALNO','AGEP']],on='SERIALNO'); G=G[(G.AGEP<30)&(G.PUMA==main)]
D=np.where((use=='dorm')|((use=='campus')&(ar>900)&(fl>=3)))[0]; print('dorm-like buildings',len(D),'gq',gqn); v=fa[D]/fa[D].sum()
for s,bd in zip(rng.choice(G.SERIALNO.values,gqn),rng.choice(D,gqn,p=v)):
    house.append((int(bd),2,1150,0,0,1,1)); persons(s,len(house)-1)
# ---------- jobs: LODES by block group, 2023
xw=pd.read_csv(f'{R}/dl/co_xwalk.csv.gz',usecols=['tabblk2020','bgrp','blklatdd','blklondd'],dtype={'tabblk2020':str,'bgrp':str})
xx=(xw.blklondd-LON0)*KX; yy=(xw.blklatdd-LAT0)*KY; cb=xw[shapely.contains_xy(city,xx,yy)].set_index('tabblk2020').bgrp; print('city blocks',len(cb))
wac=pd.read_csv(f'{R}/dl/co_wac_S000_JT00_2023.csv.gz',dtype={'w_geocode':str}); wac=wac[wac.w_geocode.isin(cb.index)]
m={0:'CNS09 CNS10X CNS12 CNS13',1:'CNS20',2:'CNS15',3:'CNS16',4:'CNS02 CNS03 CNS05 CNS06 CNS08',5:'CNS07 CNS17 CNS18',6:'CNS10 CNS11 CNS14',7:'CNS01 CNS04 CNS19'}
J=pd.DataFrame({k:wac[[c for c in v.split() if c in wac]].sum(axis=1) for k,v in m.items()}); J['bg']=wac.w_geocode.map(cb).values; J=J.groupby('bg').sum(); print('jobs in city',J.values.sum(),J.sum().to_dict())
od=pd.read_csv(f'{R}/dl/co_od_main_JT00_2023.csv.gz',usecols=['w_geocode','h_geocode','S000'],dtype={'w_geocode':str,'h_geocode':str}); iw_=od.w_geocode.isin(cb.index); ih=od.h_geocode.isin(cb.index)
OD=dict(live_work=int(od.S000[iw_&ih].sum()),commute_in=int(od.S000[iw_&~ih].sum()),commute_out=int(od.S000[~iw_&ih].sum())); print(OD)
cat=pl.basic_category.fillna('').str
def psec(k):
    T=[(2,'college|school|education'),(3,'clinic|health|medic|dental|hospital|therap|doctor|diagnos'),(1,'government|civic|public_serv|laborator'),(5,'restaurant|eatery|store|shop|bar|hotel|lodg|gym|fitness|sport|art|museum|cafe|entertain|theat|food'),(6,'financ|bank|real_estate|insur|b2b'),(4,'manufact|warehouse|wholesale|industrial|transport'),(0,'profession|technical|corporate|software|media|design|attorney|legal|engineer|research')]
    import re
    for s,r in T:
        if re.search(r,k): return s
    return 7
pl['sec']=pl.basic_category.fillna('').map(psec); pl['bg']=np.where(pl.b>=0,b.bg.values[pl.b],-1); firms=[]; ix={k:i for i,k in enumerate(geoid)}
com=np.where(np.isin(use,['com','campus']))[0]
for bgid,row in J.iterrows():
    i=ix.get(bgid); 
    if i is None: continue
    for s in range(8):
        n=int(row[s]); 
        if n<1: continue
        q_=pl.b[(pl.bg==i)&(pl.sec==s)].values
        if len(q_)==0:
            q_=com[b.bg.values[com]==i][:3]
            if len(q_)==0: q_=np.where(b.bg==i)[0][:1]
        if len(q_)==0: continue
        k=min(len(q_),max(1,int(n/ (4 if s!=2 else 25)))); q_=rng.permutation(q_)[:k]; v=rng.lognormal(0,1.15,k); x=rng.multinomial(n,v/v.sum())
        firms+= [(int(a_),s,int(e_)) for a_,e_ in zip(q_,x) if e_>0]
print('firms',len(firms),'jobs',sum(f_[2] for f_ in firms))
ppl=np.array(people); hs=np.array(house)
# microdata rents and values lag the city's medians, so scale both to match them
SC={}
for k,c_,o_,t_ in (('rent',2,0,'b25064'),('value',3,1,'b25077')):
    q=hs[:,1]==o_; f=place(t_)[1]/np.median(hs[q&(hs[:,c_]>0),c_]); hs[q,c_]=np.round(hs[q,c_]*f); SC[k]=round(float(f),3)
print('scaled',SC); print('households',len(hs)-gqn,'people',len(ppl),'(household',nhp,')')
hinc=np.bincount(ppl[:,0],ppl[:,7]+ppl[:,8],len(hs)); r=hs[:,1]==0; o=hs[:,1]==1
def gini(v): v=np.sort(v); n=len(v); return 2*(np.arange(1,n+1)@v)/(n*v.sum())-(n+1)/n
chk={'population':(len(ppl),place('b01003')[1]),'median household income':(float(np.median(hinc[r|o])),place('b19013')[1]),'median gross rent':(float(np.median(hs[r&(hs[:,2]>0),2])),place('b25064')[1]),'median home value':(float(np.median(hs[o,3])),place('b25077')[1]),'owner share':(o.sum()/(o|r).sum(),place('b25003')[2]/place('b25003')[1]),'income gini':(gini(hinc[r|o]),place('b19083')[1]),'share 18-24':(((ppl[:,1]>=18)&(ppl[:,1]<25)).mean(),float((lambda m:sum(m[k]+m[k+24] for k in range(7,11))/m[1])(place('b01001')))),'share 65+':((ppl[:,1]>=65).mean(),float((lambda m:sum(m[k]+m[k+24] for k in range(20,26))/m[1])(place('b01001'))))}
for k,(a_,t_) in chk.items(): print(f'{k:26s} synthetic {a_:12.3f}  census {t_:12.3f}')
used=sorted(set(b.bg)); rm={k:i for i,k in enumerate(used)}
ko=lambda a_,p=1:[round(float(v),p) for v in a_]
json.dump(dict(meta=dict(lon0=LON0,lat0=LAT0,od=OD,targets={k:float(v[1]) for k,v in chk.items()},synthetic={k:float(v[0]) for k,v in chk.items()},scaled=SC),
 bgs=[geoid[k] for k in used], b=dict(x=ko(b.x),y=ko(b.y),z=ko(b.z),h=ko(b.h),area=ko(b.area),bg=[rm[k] for k in b.bg],use=list(b.use),units=units.tolist(),flood=b.flood.tolist(),fire=b.fire.tolist()),
 hh=dict(zip(['b','own','rent','value','mort','mv','bd'],hs.T.tolist())),p=dict(zip(['hh','age','sex','edu','emp','stu','sec','wage','oth'],ppl.T.tolist())),f=dict(zip(['b','sec','jobs'],np.array(firms).T.tolist()))),open('data/built/city.json','w'),separators=(',',':'))
pickle=__import__('pickle'); pickle.dump(dict(g=list(b.g),city=city,bg=[BG[k][1] for k in used]),open('data/raw/geom.pkl','wb')); np.savez_compressed('data/raw/dem.npz',dem=DEM,x0=x0,y0=y0)
print(b.groupby('use').agg(n=('x','size'),units=('units','sum')))
