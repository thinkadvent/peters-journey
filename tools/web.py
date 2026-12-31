from pathlib import Path
import base64,gzip,json,zipfile,sys
root=Path(__file__).resolve().parents[1]
site=Path(sys.argv[1]) if len(sys.argv)>1 else root/'.engine/site'
out=Path(sys.argv[2]) if len(sys.argv)>2 else root
out.mkdir(exist_ok=True,parents=True)
def encode(data):return base64.b64encode(data).decode()
html=(site/'index.html').read_text()
for p in site.glob('*.png'):
    html=html.replace('"'+p.name+'"','"data:image/png;base64,'+encode(p.read_bytes())+'"')
assets={p.name:encode(gzip.compress(p.read_bytes(),compresslevel=6)) for p in site.iterdir() if p.suffix in ('.wasm','.pck')}
js='''const embedded=%s;
const nativeFetch=window.fetch.bind(window);
window.fetch=async function(input,opts){
 const name=(input.url||String(input)).split('/').pop().split('?')[0];
 if(!embedded[name]) return nativeFetch(input,opts);
 const data=Uint8Array.from(atob(embedded[name]),c=>c.charCodeAt(0));
 return new Response(new Blob([data]).stream().pipeThrough(new DecompressionStream('gzip')), {headers:{'Content-Type':name.endsWith('.wasm')?'application/wasm':'application/octet-stream'}});
};
if(location.protocol==='file:' && navigator.serviceWorker) navigator.serviceWorker.getRegistration=async()=>undefined;
const worklets=%s;
if(window.Worklet){
 const add=Worklet.prototype.addModule;
 Worklet.prototype.addModule=function(url,opts){
 const code=worklets[String(url).split('/').pop()];
 return add.call(this,code?'data:text/javascript;charset=utf-8,'+encodeURIComponent(code):url,{...opts,credentials:'omit'});
 };
}
'''%(json.dumps(assets),json.dumps({p.name:p.read_text() for p in site.glob('*worklet.js')}))
notice='Copyright 2014-2021 Adobe (Noto Sans SC, subset)\n'+(root/'game/art/OFL.txt').read_text()

html=html.replace('<script src="index.js"></script>','<script>'+js+(site/'index.js').read_text().replace('</script','<\\/script')+'</script>')
(out/'彼得之路.html').write_text(html+'\n<!-- '+notice+' -->')
with zipfile.ZipFile(out/'彼得之路-Web.zip','w',zipfile.ZIP_DEFLATED) as f:
    f.writestr("OFL.txt",notice)
    for p in site.iterdir():
        if p.name!="OFL.txt": f.write(p,p.name)
