"""Buildings, terrain, creeks and main roads for the 3D page. Whole numbers: half-metres for buildings, metres elsewhere."""
import json,pickle,numpy as np,shapely,pyarrow.parquet as pq,math
from shapely import wkb
from scipy.ndimage import map_coordinates
c=json.load(open('data/built/city.json')); G=pickle.load(open('data/raw/geom.pkl','rb')); D=np.load('data/raw/dem.npz'); b=c['b']
LON0,LAT0=c['meta']['lon0'],c['meta']['lat0']; KX=111320*math.cos(math.radians(LAT0)); KY=110990
def proj(g): return shapely.transform(g,lambda a:np.c_[(a[:,0]-LON0)*KX,(a[:,1]-LAT0)*KY])
W,E_,S,N=-5200,8600,-7400,9600; n=170; m=210
xs=np.linspace(W,E_,n); ys=np.linspace(S,N,m); X,Y=np.meshgrid(xs,ys); lon=X/KX+LON0; lat=np.radians(Y/KY+LAT0); q=2**13*256
px=(lon+180)/360*q-D['x0']*256; py=(1-np.arcsinh(np.tan(lat))/math.pi)/2*q-D['y0']*256
Z=map_coordinates(D['dem'],[py,px],order=1,mode='nearest')
P=[];ring=[]
for i,g in enumerate(G['g']):
    if b['use'][i]=='out' and b['area'][i]<45: P.append(''); ring.append([]); continue
    s=g if g.geom_type=='Polygon' else max(g.geoms,key=lambda p:p.area); s=s.simplify(1.3); r=np.round(np.asarray(s.exterior.coords)[:-1]*2).astype(int)
    if len(r)>14: r=np.round(np.asarray(s.simplify(3.5).exterior.coords)[:-1]*2).astype(int)
    if len(r)<3: ring.append([]); continue
    o=[int(r[0][0]),int(r[0][1])]; 
    for a,p in zip(r[1:],r[:-1]): o+=[int(a[0]-p[0]),int(a[1]-p[1])]
    ring.append(o)
city=G['city']; lines=lambda gs,t:[np.round(np.asarray(k.coords)).astype(int).ravel().tolist() for g in gs for k in ([g] if g.geom_type=='LineString' else getattr(g,'geoms',[])) if k.geom_type=='LineString' for k in [k.simplify(t)] if k.length>25]
box=shapely.box(W,S,E_,N); w=pq.read_table('data/raw/water.parquet').to_pandas(); wg=[(proj(wkb.loads(x)).intersection(box),k) for x,k in zip(w.geometry,w['class'])]
creek=lines([g for g,k in wg if k in('river','stream')],3); lake=[np.round(np.asarray(g.simplify(4).exterior.coords)).astype(int).ravel().tolist() for g,k in wg if g.geom_type=='Polygon' and g.area>4000]
s=pq.read_table('data/raw/segment.parquet',columns=['class','geometry']).to_pandas(); s=s[s['class'].isin(['motorway','trunk','primary','secondary','tertiary'])]; road=lines([proj(wkb.loads(x)).intersection(box) for x in s.geometry],3)
out=dict(terrain=dict(w=W,e=E_,s=S,n=N,nx=n,ny=m,z=[int(round(v)) for v in Z.ravel()]),b=dict(ring=ring,z=[int(round(v)) for v in b['z']],h=[round(v,1) for v in b['h']],bg=b['bg'],use=[dict(house=0,apt=1,com=2,campus=3,dorm=4,out=5)[u] for u in b['use']],units=b['units'],fire=[round(v,2) for v in b['fire']],flood=[round(v,2) for v in b['flood']]),creek=creek,lake=lake,road=road,edge=lines([city.exterior if city.geom_type=='Polygon' else max(city.geoms,key=lambda p:p.area).exterior],8) if False else [np.round(np.asarray(p.exterior.simplify(10).coords)).astype(int).ravel().tolist() for p in ([city] if city.geom_type=='Polygon' else city.geoms)])
json.dump(out,open('web/city.json','w'),separators=(',',':')); print(len(ring),sum(1 for r in ring if r),len(road),len(creek),len(lake))
