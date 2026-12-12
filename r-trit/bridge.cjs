'use strict';
const fs=require('node:fs'),path=require('node:path'),crypto=require('node:crypto'),{spawnSync}=require('node:child_process');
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
function run(id,text){
 const p=prepare(id,text,cases[id-1]?.converter?converter():null);
 const r=spawnSync(process.env.RSCRIPT||'Rscript',['--vanilla',path.join(__dirname,'cli.R')],{input:JSON.stringify(p),encoding:'utf8',timeout:15000,maxBuffer:2*1024*1024,windowsHide:true,env:{...process.env,OPENBLAS_NUM_THREADS:'1',OMP_NUM_THREADS:'1'}});
 if(r.error||r.status!==0)throw Error(r.error?.message||r.stderr||'R failed');
 return JSON.parse(r.stdout);
}
module.exports={converter,prepare,run,HASH,cases};
if(require.main===module){
 try{
  if(process.argv[2]==='audit'){const c=converter();console.log(JSON.stringify({audit:c.audit(),selftest:c.selfTest(),sha256:HASH},null,2));}
  else if(process.argv[2]==='all'){for(const x of cases)console.log(JSON.stringify(run(x.id,x.input)));}
  else {const id=Number(process.argv[2]);console.log(JSON.stringify(run(id,process.argv[3]??cases[id-1]?.input),null,2));}
 }catch(e){console.error(e.message);process.exitCode=1;}
}
