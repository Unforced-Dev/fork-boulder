"""Pull real Boulder from Overture Maps (one theme per process) and AWS terrain tiles."""
import sys, os, time, math, urllib.request, concurrent.futures as cf
import pyarrow.fs as fs, pyarrow.dataset as ds, pyarrow.compute as pc, pyarrow.parquet as pq
W,S,E,N = -105.301,39.964,-105.178,40.094
RAW = os.path.join(os.path.dirname(__file__),'..','data','raw')
REL = '2026-12-16.0'
def overture(th,ty):
    t=time.time()
    s=fs.S3FileSystem(anonymous=True,region='us-west-2',proxy_options=os.environ.get('HTTPS_PROXY') or os.environ.get('https_proxy'))
    b=lambda k: pc.field('bbox',k)
    f=(b('xmax')>W)&(b('xmin')<E)&(b('ymax')>S)&(b('ymin')<N)
    d=ds.dataset(f'overturemaps-us-west-2/release/{REL}/theme={th}/type={ty}/',filesystem=s,format='parquet')
    r=d.to_table(filter=f); pq.write_table(r,f'{RAW}/{ty}.parquet')
    print(ty,r.num_rows,r.column_names,f'{time.time()-t:.0f}s',flush=True)
def terrain(z=13):
    def xy(lon,lat):
        n=2**z; r=math.radians(lat)
        return int((lon+180)/360*n), int((1-math.asinh(math.tan(r))/math.pi)/2*n)
    x0,y0=xy(W-.03,N+.02); x1,y1=xy(E+.02,S-.02)
    def g(p):
        x,y=p
        open(f'{RAW}/t_{z}_{x}_{y}.png','wb').write(urllib.request.urlopen(f'https://s3.amazonaws.com/elevation-tiles-prod/terrarium/{z}/{x}/{y}.png',timeout=60).read())
    ps=[(x,y) for x in range(x0,x1+1) for y in range(y0,y1+1)]
    with cf.ThreadPoolExecutor(8) as ex: list(ex.map(g,ps))
    print('terrain',len(ps),'tiles')
terrain() if sys.argv[1]=='terrain' else overture(*sys.argv[1].split('/'))
