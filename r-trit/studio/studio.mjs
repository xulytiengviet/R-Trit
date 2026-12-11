const $=id=>document.getElementById(id);
const HASH='8137cdf0949444f5e7cec215befc9391d768701c9dafc5f93adcf3d0e58ba708';
let c=null,webR=null,cases=[],last=null;
const rstr=s=>s.length?'intToUtf8(c('+Array.from(s,ch=>ch.codePointAt(0)).join(',')+'))':'""';
const fetchOK=async url=>{const r=await fetch(url);if(!r.ok)throw Error('Missing '+url);return r;};
$('converter').onchange=async()=>{
 c=null;try{
 const f=$('converter').files[0]; if(!f)return;
 const b=await f.arrayBuffer(),h=Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256',b)),x=>x.toString(16).padStart(2,'0')).join('');
 if(h!==HASH)throw Error('Sai SHA-256');
 const u=URL.createObjectURL(new Blob([b],{type:'text/javascript'}));
 try{await import(u);}finally{URL.revokeObjectURL(u);}
 const v=globalThis.CVNSSConverter;if(!v?.selfTest().ok)throw Error('Self-test lỗi');c=v;
 $('status').textContent='Converter hợp lệ; R '+(webR?'sẵn sàng':'chưa sẵn sàng');
 }catch(e){$('status').textContent=e.message;}
};
$('case').onchange=()=>{$('input').value=cases[Number($('case').value)-1].input;};
$('run').onclick=async()=>{
 $('run').disabled=true;$('save').disabled=true;last=null;
 try{
 const id=Number($('case').value),item=cases[id-1],text=$('input').value;
 if(new TextEncoder().encode(text).length>8192||text.includes('\0'))throw Error('Input quá lớn hoặc NUL');
 if(item.converter&&!c)throw Error('Chọn converter hợp lệ trước');
 const encoded=item.converter?c.fromCqn(text).cvss:'',decoded=item.converter?c.fromCvss(encoded).cqn:'';
 const candidates=item.converter&&/^\p{L}+$/u.test(encoded)?c.candidatesForWord(encoded):[];
 const cv=candidates.length?'c('+candidates.map(rstr).join(',')+')':'character()';
 const obj=await webR.evalR('paste(capture.output(dput(rt_case('+id+','+rstr(text)+','+rstr(encoded)+','+rstr(decoded)+','+cv+','+(item.converter?'TRUE':'FALSE')+'))),collapse="\\n")');
 try{const j=await obj.toJs();last={schema:'r-trit.browser-result/1',id,input:text,converter_sha256:item.converter?HASH:null,backend:'WebR',result_r:j.values.join('\n')};$('out').textContent=last.result_r;$('save').disabled=false;}finally{await webR.destroy(obj);}
 }catch(e){$('out').textContent=e.message;}finally{$('run').disabled=false;}
};
$('save').onclick=()=>{if(!last)return;const u=URL.createObjectURL(new Blob([JSON.stringify(last,null,2)],{type:'application/json'}));const a=document.createElement('a');a.href=u;a.download='r-trit-result.json';a.click();setTimeout(()=>URL.revokeObjectURL(u),1000);};
try{
 cases=await (await fetchOK('../cases.json')).json();
 for(const x of cases){const o=document.createElement('option');o.value=x.id;o.textContent=x.id+'. '+x.title;$('case').append(o);}
 $('case').onchange();
 const {WebR}=await import('./runtime/webr.mjs');
 webR=new WebR({baseUrl:new URL('./runtime/',location.href).href});
 await webR.init();await webR.evalRVoid(await (await fetchOK('../core.R')).text());await webR.evalRVoid('rt_selftest()');
 $('status').textContent='R sẵn sàng; self-test đạt';$('run').disabled=false;
}catch(e){webR=null;$('status').textContent='Không khởi tạo được R: '+e.message+'. Xem README để cài runtime.';}
