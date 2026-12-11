'use strict';
// Explicit local CLI integration. Do not download or execute remote code automatically.
const fs=require('node:fs'),path=require('node:path'),os=require('node:os'),{spawnSync}=require('node:child_process'),assert=require('node:assert/strict');
const pins={kifa:'d53749ebaa7ff965e428b5f321b048fb72959b2f',B27:'8965d7d287bcd1c4e1613bfc43576e53bed5bedc'};
function exec(bin,args,cwd){const r=spawnSync(bin,args,{cwd,encoding:'utf8',timeout:30000,maxBuffer:4*1024*1024,windowsHide:true});if(r.error||r.status!==0)throw Error(r.error?.message||r.stderr);return r.stdout.trim();}
function check(dir,key){dir=path.resolve(dir);assert.equal(exec('git',['rev-parse','HEAD'],dir),pins[key]);assert.equal(exec('git',['status','--porcelain','--untracked-files=no'],dir),'');return dir;}
const [mode,dir,text='tôi yêu tiếng việt']=process.argv.slice(2);
try{
 if(mode==='kifa'){
  const cwd=check(dir,'kifa');console.log(exec(process.execPath,['bin/kifa.js','predict',text,'--limit','3'],cwd));
 }else if(mode==='b27'){
  const cwd=check(dir,'B27'),tmp=fs.mkdtempSync(path.join(os.tmpdir(),'rtrit-'));
  try{const input=path.join(tmp,'in.txt'),packed=path.join(tmp,'out.b27'),restored=path.join(tmp,'restored.txt');
   fs.writeFileSync(input,text);exec(process.execPath,['native.cjs','c',input,packed],cwd);exec(process.execPath,['native.cjs','d',packed,restored],cwd);
   assert.deepEqual(fs.readFileSync(input),fs.readFileSync(restored));
   console.log(JSON.stringify({input_bytes:fs.statSync(input).size,container_bytes:fs.statSync(packed).size,exact:true,revision:pins.B27}));
  }finally{fs.rmSync(tmp,{recursive:true,force:true});}
 }else throw Error('Usage: node integrations.cjs kifa|b27 <local checkout> [text]');
}catch(e){console.error(e.message);process.exitCode=1;}
