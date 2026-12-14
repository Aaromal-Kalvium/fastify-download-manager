import tomllib,json,requests,concurrent.futures as cf
from pathlib import Path
d=Path('target');d.mkdir(exist_ok=True)
pk=[p for p in tomllib.loads(Path('Cargo.lock').read_text())['package'] if 'source' in p]
def query(group):
 r=requests.post('https://api.osv.dev/v1/querybatch',json={'queries':[{'package':{'name':x['name'],'ecosystem':'crates.io'},'version':x['version']} for x in group]},timeout=45);r.raise_for_status()
 result=r.json()['results'];assert len(result)==len(group) and not any(x.get('next_page_token') for x in result)
 return [(x['name'],x['version'],x['source'],[v['id'] for v in z.get('vulns',[])]) for x,z in zip(group,result)]
with cf.ThreadPoolExecutor(4) as pool:
 rows=sum(pool.map(query,[pk[i:i+80] for i in range(0,len(pk),80)]),[])
(d/'osv-versions.json').write_text(json.dumps(rows))
print(len(rows),[x[:2]+(x[-1],) for x in rows if x[-1]])

commits=sorted({x['source'].split('#')[-1] for x in pk if x['source'].startswith('git+')})
r=requests.post('https://api.osv.dev/v1/querybatch',json={'queries':[{'commit':s} for s in commits]},timeout=45)
r.raise_for_status()
results=r.json()['results']
assert len(results)==len(commits)
(d/'osv-commits.json').write_text(json.dumps(dict(zip(commits,results))))
print('Git commits',len(commits),results)
