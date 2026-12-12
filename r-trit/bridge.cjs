'use strict';
const fs=require('node:fs'),path=require('node:path'),crypto=require('node:crypto'),{spawnSync,spawn}=require('node:child_process');
const HASH='8137cdf0949444f5e7cec215befc9391d768701c9dafc5f93adcf3d0e58ba708';
const cases=require('./cases.json');
function converter(file=process.env.CVNSS_CONVERTER){
 if(!file)throw Error('Set CVNSS_CONVERTER to the authorized local file');
 const p=path.resolve(file);
 if(crypto.createHash('sha256').update(fs.readFileSync(p)).digest('hex')!==HASH)throw Error('Converter fingerprint mismatch');
 const c=require(p); if(!c.selfTest().ok)throw Error('Converter self-test failed'); return c;
}
function prepare(id,text,c){
 if(!Number.isInteger(id)||id<1||id>cases.length||typeof text!=='string'||Buffer.byteLength(text)>8192||text.includes('\0'))throw Error('Invalid request');
 const item=cases[id-1];
 if(item.fixed && text!=='') throw Error('Bài mẫu cố định dùng text rỗng. Sửa mã trong giáo trình để thay dữ liệu.');
 let encoded='',decoded='',candidates=[];
 if(item.converter){
  if(!c)throw Error('Missing converter');
  encoded=c.fromCqn(text).cvss; decoded=c.fromCvss(encoded).cqn;
  if(/^\p{L}+$/u.test(encoded)) candidates=c.candidatesForWord(encoded);
 }
 return {id,text,encoded,decoded,candidates,converted:item.converter,converter_sha256:item.converter?HASH:null};
}
const env={...process.env,OPENBLAS_NUM_THREADS:'1',OMP_NUM_THREADS:'1'};
const args=vlang=>['--vanilla',path.join(__dirname,'cli.R'),...(vlang?['--vlang']:[])];
function run(id,text,{vlang=false}={}){
 const p=prepare(id,text,cases[id-1]?.converter?converter():null);
 const r=spawnSync(process.env.RSCRIPT||'Rscript',args(vlang),{input:JSON.stringify(p),encoding:'utf8',timeout:15000,maxBuffer:2*1024*1024,windowsHide:true,env});
 if(r.error||r.status!==0)throw Error(r.error?.message||r.stderr||'R failed');
 return JSON.parse(r.stdout);
}
// One outstanding line avoids interleaving output. Errors in one lesson do not
// consume the response of the next lesson. Call close() in a finally block.
function createSession({vlang=false}={}){
 const child=spawn(process.env.RSCRIPT||'Rscript',[...args(vlang),'--session'],{env,windowsHide:true});
 let pending,ended,err='',buf='',queue=Promise.resolve(),cv;
 function finish(error){
  if(ended)return;
  ended=error;
  if(pending){clearTimeout(pending.timer);pending.reject(error);pending=null;}
  child.kill();
 }
 child.once('error',finish);
 child.stdin.once('error',finish);
 child.stderr.setEncoding('utf8').on('data',s=>{err=(err+s).slice(-4096)});
 child.once('close',()=>finish(Error(err||'R session closed')));
 child.stdout.setEncoding('utf8').on('data',s=>{
  buf+=s;
  if(Buffer.byteLength(buf)>2*1024*1024)return finish(Error('Response too large'));
  if(!buf.includes('\n'))return;
  if(!pending || !buf.endsWith('\n'))return finish(Error('Unexpected R output'));
  let response;
  try{response=JSON.parse(buf)}catch(e){return finish(e)}
  buf='';
  const p=pending;
  pending=null;
  clearTimeout(p.timer);
  if(response.error)p.reject(Error(response.error));
  else if(response.id!==p.id){const e=Error('Unexpected lesson');p.reject(e);finish(e)}
  else p.resolve(response);
 });
 return {
  run(id,text){
   const task=queue.then(()=>{
    if(ended)throw ended;
    const p=prepare(id,text,cases[id-1]?.converter?(cv??=converter()):null);
    return new Promise((resolve,reject)=>{
     pending={id,resolve,reject,timer:setTimeout(()=>finish(Error('R timeout')),15000)};
     child.stdin.write(JSON.stringify(p)+'\n');
    });
   });
   queue=task.catch(()=>{});
   return task;
  },
  close(){finish(Error('R session closed'))}
 };
}
module.exports={converter,prepare,run,createSession,HASH,cases};
if(require.main===module)(async()=>{
 const argv=process.argv.slice(2),vlang=argv[0]==='--vlang';
 if(vlang)argv.shift();
 if(argv[0]==='audit'){const c=converter();console.log(JSON.stringify({audit:c.audit(),selftest:c.selfTest(),sha256:HASH},null,2));}
 else if(argv[0]==='all'){
  const session=createSession({vlang});
  try{for(const x of cases)console.log(JSON.stringify(await session.run(x.id,x.input)))}
  finally{session.close()}
 }else{const id=Number(argv[0]);console.log(JSON.stringify(run(id,argv[1]??cases[id-1]?.input,{vlang}),null,2))}
})().catch(e=>{console.error(e.message);process.exitCode=1});
