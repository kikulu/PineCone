import sys,glob
def check(path):
    s=open(path,encoding='utf-8').read();i=0;st=[];n=len(s);line=1
    pairs={')':'(',']':'[','}':'{'}
    def skip_string(i):
        nonlocal line
        raw=False
        if s[i]=='r': raw=True;i+=1
        q=s[i]; triple=s[i:i+3]==q*3
        i+= 3 if triple else 1
        while i<n:
            c=s[i]
            if c=='\n': line+=1
            if not raw and c=='\\': i+=2;continue
            if triple and s[i:i+3]==q*3: return i+3
            if not triple and c==q: return i+1
            if not raw and c=='$' and i+1<n and s[i+1]=='{':
                i=skip_code(i+2,'}');continue
            i+=1
        raise Exception('unterminated string line %d'%line)
    def skip_code(i,end):
        nonlocal line
        depth=[]
        while i<n:
            c=s[i]
            if c=='\n': line+=1
            if s[i:i+2]=='//': 
                while i<n and s[i]!='\n': i+=1
                continue
            if s[i:i+2]=='/*':
                j=s.index('*/',i);line+=s[i:j].count('\n');i=j+2;continue
            if c in '"\'' or (c=='r' and i+1<n and s[i+1] in '"\'' and not (s[i-1].isalnum() or s[i-1]=='_')):
                i=skip_string(i);continue
            if c in '([{': depth.append((c,line))
            elif c in ')]}':
                if not depth:
                    if c==end: return i+1
                    raise Exception('unmatched %s line %d'%(c,line))
                o,l=depth.pop()
                if o!=pairs[c]: raise Exception('mismatch %s(line %d) vs %s line %d'%(o,l,c,line))
            i+=1
        if depth: raise Exception('unclosed %s from line %d'%depth[-1])
        return i
    skip_code(0,None)
ok=True
for f in glob.glob('lib/**/*.dart',recursive=True)+glob.glob('test/*.dart'):
    try: check(f)
    except Exception as e: ok=False;print(f,e)
print('ok' if ok else 'FAIL')
