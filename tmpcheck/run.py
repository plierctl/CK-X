import json,re,subprocess,sys,time,glob,os
e=sys.argv[1]; B=f'facilitator/assets/exams/ckad/{e}'
def sh(a,t=240):
    try: p=subprocess.run(['timeout',str(t),'bash',*a],capture_output=True,text=True,stdin=subprocess.DEVNULL); return p.returncode,(p.stdout+p.stderr)
    except Exception as x: return 99,str(x)
Q=json.load(open(B+'/assessment.json'))['questions']
for f in sorted(glob.glob(B+'/scripts/setup/q*_setup.sh'),key=lambda f:int(re.search(r'q(\d+)_',f)[1])):
    rc,o=sh([f]); 
    if rc: print('SETUP',f,rc,o[-200:])
time.sleep(25)
def grade(): return {(q['id'],v['verificationScriptFile']):sh([f"{B}/scripts/validation/{v['verificationScriptFile']}"],40) for q in Q for v in q['verification']}
for k,v in grade().items():
    if v[0]==0: print('FREE',k)
t=open(B+'/answers.md').read()
over={('001','5'):"kubectl set image deployment/broken-app -n troubleshooting '*=nginx:latest'",
('001','8'):"kubectl get pod logging-pod -n troubleshooting -o json | jq 'del(.status,.metadata.uid,.metadata.resourceVersion,.spec.nodeName)|.spec.containers|=map(if .name==\"cpu-consumer\" then .resources={limits:{cpu:\"100m\",memory:\"50Mi\"}} else . end)' > /tmp/p.json; kubectl replace --force -f /tmp/p.json"}
for q in Q:
    i=q['id']; m=re.search(rf'^## Question {i}\b.*?(?=^## Question |\Z)',t,re.S|re.M)
    if (e,i) in over: s=over[(e,i)]
    else:
        s=''; 
        for lang,b in re.findall(r'^```(\w*)\n(.*?)^```',m[0],re.S|re.M):
            if e=='001' and lang=='yaml': s+="\ncat <<'XEOF' | kubectl apply -f -\n"+b+"\nXEOF\n"
            elif e=='001' and i not in('14','21'): s+='\n'.join(l for l in b.splitlines() if re.match(r'kubectl (create|set image|expose|label)',l) and not (re.search('```yaml',m[0]) and 'clusterrole' in l))+'\n'
            elif lang=='bash': s+='\n'.join(l for l in b.splitlines() if not re.match(r'\s*kubectl (exec|edit|logs)',l))+'\n'
    open('/tmp/a.sh','w').write(s); rc,o=sh(['/tmp/a.sh'],300)
    for l in o.splitlines():
        if re.search(r'error|invalid|cannot',l,re.I) and 'AlreadyExists' not in l: print('ANSWER',i,l[:200]); break
end=time.time()+420
while True:
    g=grade(); bad={k:v for k,v in g.items() if v[0]}
    if not bad or time.time()>end: break
    time.sleep(10)
print('RESULT',e,'pass',len(g)-len(bad),'of',len(g))
for k,v in bad.items(): print('FAIL',k,v[1][:600])
print(subprocess.run('kubectl get pods -A | grep -vE "Running|Completed"',shell=True,capture_output=True,text=True).stdout)
