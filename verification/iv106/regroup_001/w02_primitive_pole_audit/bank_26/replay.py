import hashlib,sys,importlib.util
from pathlib import Path
p=Path('/mnt/data/bank25_recovery/recover.py');b=p.read_bytes();assert hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()=='f4b8feaced25cdb36b5cf51ea9f7d867afa4150a'
s=importlib.util.spec_from_file_location('bank25',p);m=importlib.util.module_from_spec(s);s.loader.exec_module(m)
from fractions import Fraction as F
assert F(308,125)-F(487,200)==F(29,1000)
m.BP=487/200
m.run(sys.argv[1],*map(int,sys.argv[2:]))
