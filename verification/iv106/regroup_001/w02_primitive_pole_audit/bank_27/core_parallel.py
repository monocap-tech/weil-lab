"""C27.05j': authenticate once, fork read-only cache, bounded disjoint range."""
import hashlib,json,time,sys,multiprocessing as mp
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
root=Path(__file__).resolve().parent
pins={'core_chunk.py':'1a62f1e2fa081ab6e5f75ed0ab7d2096b92c5e78','core_chunk_summary.json':'184d7b8dcf7e0f5b0ecb3b2ec784bf6ff80b14fb'}
def pinned(n):
 b=(root/n).read_bytes();assert hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()==pins[n];return b

def main():
 lo,hi,workers=map(int,sys.argv[1:]);assert 4<=lo<hi<=4096 and 1<=workers<=4
 # No overwrite of a prior row (an interrupted run must be reconciled explicitly).
 assert all(not (root/'core_chunk_rows'/f'{j}.jsonl').exists() for j in range(lo,hi))
 prior=json.loads(pinned('core_chunk_summary.json'));pinned('core_chunk.py')
 t=time.monotonic();import core_chunk as c
 assert c.ns['digests']==prior['manifest'];load=time.monotonic()-t
 manifest=hashlib.sha256(json.dumps(prior['manifest'],separators=(',',':')).encode()).hexdigest()
 print('authenticated load',load,flush=True)
 dest=root/f'core_parallel_{lo}_{hi}.jsonl';assert not dest.exists()
 start=time.monotonic()
 with ProcessPoolExecutor(max_workers=workers,mp_context=mp.get_context('fork')) as pool, dest.open('x') as f:
  for j,row in zip(range(lo,hi),pool.map(c.fiber,range(lo,hi),chunksize=1)):
   assert int(row['j'])==j
   f.write(json.dumps(row,separators=(',',':'))+'\n');f.flush()
   print(j,row['seconds'],flush=True)
 elapsed=time.monotonic()-start
 print('execution',elapsed,flush=True)
 timing=dict(lo=lo,hi=hi,workers=workers,load_seconds=load,execution_seconds=elapsed,manifest_sha256=manifest,receipt_sha256=hashlib.sha256(dest.read_bytes()).hexdigest())
 (root/f'core_parallel_{lo}_{hi}_timing.json').write_text(json.dumps(timing,separators=(',',':'))+'\n')
if __name__=='__main__':main()
