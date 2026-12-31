from pathlib import Path
import os,json,socket,subprocess as sp,sys,time,threading,queue
root=Path.cwd()
output=Path(__file__).parent
exe=next(root.parent.glob('Godot_v4.7.2*/*console.exe'))
log=open(output/'inspector.log','w')
port=63172
q=queue.Queue()
def read():
    while True:
        t=fp.readline()
        if not t:return
        if not t.startswith(b'Content-Length:'):continue
        n=int(t.split(b':')[-1])
        while fp.readline().strip():pass
        q.put(json.loads(fp.read(n)))
def emit(method,params,id=None):
    it={'jsonrpc':'2.0','method':method,'params':params}
    if id:it['id']=id
    body=json.dumps(it).encode()
    sock.sendall(('Content-Length: %d\r\n\r\n'%len(body)).encode()+body)
proc=sp.Popen([str(exe),'--headless','--editor','--path','.', '--lsp-port',str(port),'--quit-after','5600'],stdout=log,stderr=log,creationflags=sp.CREATE_NO_WINDOW)
try:
    for _ in range(120):
        try:
            sock=socket.create_connection(('127.0.0.1',port),timeout=.5)
            break
        except OSError:time.sleep(.35)
    sock.settimeout(None)
    fp=sock.makefile('rb')
    threading.Thread(target=read,daemon=True).start()
    emit('initialize',{'processId':os.getpid(),'rootUri':root.as_uri(),'rootPath':str(root),'capabilities':{},'workspaceFolders':[{'name':root.name,'uri':root.as_uri()}]},1)
    while q.get(timeout=45).get('id')!=1:pass
    emit('initialized',{})
    files=list(Path('Han').rglob('*.gd'))+list(Path('Joc').rglob('*.gd'))
    for f in files:
        emit('textDocument/didOpen',dict(textDocument={'uri':f.resolve().as_uri(),'version':1,'languageId':'gdscript','text':f.read_text('utf-8-sig')}))
    results={}
    while len(results)<len(files):
        try:d=q.get(timeout=9)
        except queue.Empty:break
        if d.get('method')!='textDocument/publishDiagnostics':continue
        info=d['params']
        results[info['uri']]=info['diagnostics']
    print(len(results),len(files),sum(map(len,results.values())))
    (output/'inspector.json').write_text(json.dumps(results,ensure_ascii=False),encoding='utf-8')
    emit('shutdown',{},2);emit('exit',{})
    sock.close()
finally:
    if proc.poll()==None:
        try:proc.wait(3)
        except sp.TimeoutExpired:proc.terminate()
