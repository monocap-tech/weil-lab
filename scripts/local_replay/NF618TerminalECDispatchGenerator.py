"""Generate a bounded, source-bound universal receiver proposal; never invoke Lean."""
import re,json,hashlib,zipfile
from pathlib import Path
from collections import Counter
H=lambda b:hashlib.sha256(b).hexdigest()
def need(x,msg):
    if not x:raise ValueError(msg)
def generate(work,E,hi,wi,comb,ledger,graph):
    root=work/'WeilDefect/Generated'
    bank=(root/'NF690/Bank.lean').read_text()
    coverage=(root/'NF690/Coverage.lean').read_text()
    compact=(root/'NF687/Compact.lean').read_text()
    need(re.search(r'theorem nf690OriginalBank_size\s*:\s*nf690OriginalBank\.size\s*=\s*nf687Size',bank),'bank size interface')
    need(re.search(r'def nf687Size\s*:\s*(?:ℕ|Nat)\s*:=\s*7835\b',compact),'concrete bank size')
    need(re.search(r'theorem nf690OriginalCoverage\s*:\s*neutralNF624CoverageCheck nf690OriginalBank \(neutralNF624Index nf690OriginalBank\)\s*=\s*true',coverage),'coverage interface')
    # Read the actual list-definition tree of the combined receiver and its
    # imported receivers. Do not assume a sorted list or use a hash as proof.
    defs={}
    stages=('NF690Combined','NF696Concrete','NF698Unified','NF701Unified','NF703Attachment')
    for stage in stages:
        for p in sorted((root/stage).glob('*.lean')):
            mod='WeilDefect.Generated.'+stage+'.'+p.stem
            if mod not in graph:continue
            src=p.read_text()
            for m in re.finditer(r'(?m)^def\s+([A-Za-z_]\w*)\s*:\s*List\s+(?:ℕ|Nat)\s*:=\s*',src):
                name=m.group(1);need(name not in defs,'duplicate list definition '+name)
                defs[name]=(src[m.end():],mod)
    token=re.compile(r'\s*(\+\+|[A-Za-z_]\w*|\d+|[\[\](),])')
    def parse(name):
        need(name in defs,'missing list definition '+name)
        s,mod=defs[name];pos=0
        def peek():
            m=token.match(s,pos);return m.group(1) if m else None
        def pop(expect=None):
            nonlocal pos
            m=token.match(s,pos);need(m is not None,'list grammar '+name)
            t=m.group(1);need(expect is None or t==expect,'expected '+str(expect)+' in '+name)
            pos=m.end();return t
        def atom():
            t=pop()
            if t=='(':
                x=expr();pop(')');return x
            if t=='[':
                xs=[]
                if peek()!=']':
                    while True:
                        q=pop();need(q.isdigit(),'nonliteral list '+name);xs.append(int(q))
                        if peek()!=',':break
                        pop(',')
                pop(']');return ('list',tuple(xs))
            need(re.fullmatch(r'[A-Za-z_]\w*',t) is not None,'unsupported atom '+name)
            return ('ref',t)
        def expr():
            x=atom()
            while peek()=='++':
                pop('++');x=('append',x,atom())
            return x
        out=expr()
        rest=s[pos:];need(not rest.strip() or rest.startswith('\n') or rest.lstrip().startswith('--'),'unparsed expression '+name)
        return out
    def render(x):
        if x[0]=='ref':return x[1]
        if x[0]=='list':return '['+', '.join(map(str,x[1]))+']'
        return '('+render(x[1])+' ++ '+render(x[2])+')'
    paths={};used={}
    def walk(x,steps,stack):
        kind=x[0]
        if kind=='ref':
            n=x[1];need(n not in stack,'recursive list '+n)
            y=parse(n);used[n]={'module':defs[n][1],'expression':render(y)}
            walk(y,steps+[('change',render(y))],stack|{n})
        elif kind=='append':
            walk(x[1],steps+[('left',render(x))],stack)
            walk(x[2],steps+[('right',render(x))],stack)
        else:
            for i in x[1]:
                need(i not in paths,'duplicate combined member '+str(i))
                paths[i]=steps+[('literal',render(x))]
    walk(('ref','nf690CombinedCertifiedSlots'),[],set())
    need(set(paths)==set(comb['combined']['slots']) and len(paths)==3327,'combined actual list membership census')
    route={}
    for g in hi['groups']+wi['groups']:
        for rec in g.get('records',[]):
            i,mod,decl,h=rec
            need(i not in route and i not in paths,'route duplicate '+str(i))
            need(graph[mod]['sha256']==h,'source graph receipt binding '+mod)
            route[i]=(mod,decl)
    need(len(route)==4508 and set(route)|set(paths)==set(range(7835)),'complete exclusive routing')
    need(all((s['certified_group']=='combined')==(s['index'] in paths) for s in ledger['slots']),'ledger routing')
    # Use small natural-number interval elimination. Combined cases use explicit
    # append-membership paths and kernel decisions only on literal leaf lists.
    # No native_decide, sorry, axioms, numerical table reproving, or downstream solve.
    module='WeilDefect.Generated.NF618TerminalUniversal'
    out=E/'dispatch-source';out.mkdir()
    files={};audit=[];leafmeta=[]
    prop='neutralNF690TableSound (neutralNF624BankRead nf690OriginalBank i)'
    def emit(n,imports,body):
        p=out/(n+'.lean')
        text=''.join('import '+m+'\n' for m in sorted(set(imports)))+'\nnamespace WeilDefect\n\nset_option maxRecDepth 100000\nset_option maxHeartbeats 0\n\n'+body+'\nend WeilDefect\n'
        p.write_text(text);files[p.name]=H(p.read_bytes())
    def name(lo,hi):return f'nf618TerminalRange{lo:04d}_{hi:04d}'
    def th(lo,hi):
        return f'theorem {name(lo,hi)} (i : ℕ) (hl : {lo} ≤ i) (hu : i < {hi}) :\n    {prop} := by\n'
    def case(i):
        if i in route:return '  · exact '+route[i][1]+'\n'
        s=f'  · exact nf690CombinedCertifiedSound {i} (by\n'
        for op,ex in paths[i]:
            s+=f'      change {i} ∈ {ex}\n'
            if op in ('left','right'):
                s+='      apply List.mem_append.mpr\n      '+op+'\n'
            elif op=='literal':
                s+='      decide +kernel\n'
        return s.rstrip() + ')\n'
    def join(lo,mid,hi):
        return th(lo,hi)+f'  by_cases h : i < {mid}\n  · exact {name(lo,mid)} i hl h\n  · exact {name(mid,hi)} i (by omega) hu\n\n'
    def leaf(lo,hi):
        s=th(lo,hi)
        if hi-lo==1:
            s+=f'  have h : i = {lo} := by omega\n  subst i\n'
            # Remove bullet at this single-case root.
            s+=case(lo).replace('  · exact','  exact',1)
        else:
            s+='  have h : '+' ∨ '.join(f'i = {j}' for j in range(lo,hi))+' := by omega\n'
            s+='  rcases h with '+' | '.join(['rfl']*(hi-lo))+'\n'
            s+=''.join(case(j) for j in range(lo,hi))
        return s+'\n'
    # A module contains up to four 16-case leaves and its local binary tree.
    blocks=[]
    def local_tree(xs):
        if len(xs)==1:return '',xs[0]
        k=len(xs)//2;a,x=local_tree(xs[:k]);b,y=local_tree(xs[k:])
        lo,mid=x;mid2,hi=y;need(mid==mid2,'noncontiguous local range')
        audit.append(name(lo,hi));return a+b+join(lo,mid,hi),(lo,hi)
    for lo in range(0,7835,64):
        hi=min(lo+64,7835);ranges=[(a,min(a+16,hi)) for a in range(lo,hi,16)]
        body=''
        for a,b in ranges:
            body+=leaf(a,b);audit.append(name(a,b))
        joins,pair=local_tree(ranges);body+=joins
        need(pair==(lo,hi),'local coverage')
        imports=['Mathlib.Tactic','WeilDefect.Generated.NF690Combined.Receiver'] if any(i in paths for i in range(lo,hi)) else ['Mathlib.Tactic']
        imports+=[route[i][0] for i in range(lo,hi) if i in route]
        n=f'Block{lo:04d}_{hi:04d}';emit(n,imports,body)
        blocks.append((lo,hi,n))
        leafmeta.append({'range':[lo,hi],'module':module+'.'+n,'individual':sum(i in route for i in range(lo,hi)),'combined':sum(i in paths for i in range(lo,hi))})
    def global_tree(xs):
        if len(xs)==1:return xs[0]
        k=len(xs)//2;lo,mid,a=global_tree(xs[:k]);mid2,hi,b=global_tree(xs[k:])
        need(mid==mid2,'noncontiguous global range')
        n=f'Join{lo:04d}_{hi:04d}'
        emit(n,['Mathlib.Tactic',module+'.'+a,module+'.'+b],join(lo,mid,hi))
        audit.append(name(lo,hi));return lo,hi,n
    lo,hi,top=global_tree(blocks);need((lo,hi)==(0,7835),'global range')
    body=f'''theorem nf618OriginalUniversalTables :
    ∀ i < nf690OriginalBank.size, neutralNF690TableSound (neutralNF624BankRead nf690OriginalBank i) := by
  intro i hi
  rw [nf690OriginalBank_size] at hi
  change i < 7835 at hi
  exact {name(0,7835)} i (Nat.zero_le i) hi

theorem nf618OriginalUniversalAllMoments :
    neutralNF624AllMomentsSound
      (neutralNF624Lookup nf690OriginalBank (neutralNF624Index nf690OriginalBank)) := by
  exact neutralNF690AllMoments_of_tables nf690OriginalBank
    (neutralNF624Index nf690OriginalBank) nf618OriginalUniversalTables
    (neutralNF624Index_coverage nf690OriginalBank nf690OriginalCoverage)
'''
    emit('Receiver',[module+'.'+top,'WeilDefect.Generated.NF690.Coverage'],body)
    audit+=['nf618OriginalUniversalTables','nf618OriginalUniversalAllMoments']
    need(len(audit)==len(set(audit)),'duplicate audit target')
    emit('Audit',[module+'.Receiver'],''.join('#print axioms WeilDefect.'+n+'\n' for n in audit))
    # Detect source name overlap and preserve deterministic output.
    need(all(module+'.'+n[:-5] not in graph for n in files),'dispatch module overlaps frozen graph')
    manifest={'scope':'Uncompiled candidate only; exact source routing and bounded index partition, no new native theorem','bank_size':7835,'rows':37994,'combined':len(paths),'individual':len(route),'combined_list_definitions':used,'blocks':leafmeta,'max_literal_membership_leaf':max(len(re.findall(r'\d+',steps[-1][1])) for steps in paths.values()),'max_membership_path_steps':max(map(len,paths.values())),'modules':files,'audit_targets':['WeilDefect.'+n for n in audit],'terminal_targets':['WeilDefect.nf618OriginalUniversalTables','WeilDefect.nf618OriginalUniversalAllMoments'],'allowed_axioms':['propext','Classical.choice','Quot.sound'],'graph_sha256':H(json.dumps(graph,sort_keys=True,separators=(',',':')).encode())}
    (out/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    with zipfile.ZipFile(E/'dispatch-source.zip','w',compression=zipfile.ZIP_DEFLATED,compresslevel=9) as z:
        for p in sorted(out.iterdir()):
            info=zipfile.ZipInfo(p.name,date_time=(1980,1,1,0,0,0));info.compress_type=zipfile.ZIP_DEFLATED
            z.writestr(info,p.read_bytes())
    summary={'status':'DISPATCH_SOURCE_GENERATED_UNCOMPILED','tables':7835,'rows':37994,'combined':3327,'individual':4508,'blocks':len(blocks),'modules':len(files),'audit_targets':len(audit),'combined_list_definitions':len(used),'max_literal_membership_leaf':manifest['max_literal_membership_leaf'],'max_membership_path_steps':manifest['max_membership_path_steps'],'graph_sha256':manifest['graph_sha256'],'manifest_sha256':H((out/'manifest.json').read_bytes()),'source_zip_sha256':H((E/'dispatch-source.zip').read_bytes()),'native_execution':False,'new_admissions':0}
    (E/'dispatch-summary.json').write_text(json.dumps(summary,indent=2)+'\n')
    print(json.dumps(summary),flush=True)
    return summary
