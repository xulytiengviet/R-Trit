'use strict';
const assert=require('node:assert/strict'),{run,cases}=require('./bridge.cjs'),{spawnSync}=require('node:child_process'),path=require('node:path');
for(const item of cases.filter(x=>!x.converter)){
 const out=run(item.id,item.input);assert.equal(out.id,item.id);assert.ok(out.result);if(item.fixed)assert.ok('answer' in out.result);assert.equal(out.schema,'r-trit.result/1');
}
if(process.env.CVNSS_CONVERTER)for(const item of cases.filter(x=>x.converter))assert.equal(run(item.id,item.input).id,item.id);
const r=spawnSync(process.env.RSCRIPT||'Rscript',['--vanilla',path.join(__dirname,'model-eval.R'),path.join(__dirname,'fixtures/predictions.jsonl')],{encoding:'utf8',timeout:30000});
assert.equal(r.status,0,r.stderr);const e=JSON.parse(r.stdout);assert.equal(e.records,4);assert.ok(e.syllable_error.baseline>0);assert.equal(e.syllable_error.candidate,0);assert.equal(e.character_error.candidate,0);
console.log('Native public demo and paired evaluation smoke passed');
for (const [exe,args] of [
 [process.execPath,["r-trit/session.test.cjs"]],
 [process.env.RSCRIPT||"Rscript",["--vanilla","r-trit/vlang/check.R"]],
 [process.execPath,['r-trit/hoc/check.mjs']],
 [process.env.RSCRIPT||'Rscript',['--vanilla','r-trit/hoc/check.R']]
]) {
 const check=spawnSync(exe,args,{cwd:path.resolve(__dirname,'..'),encoding:'utf8',timeout:60000});
 assert.equal(check.status,0,check.stderr||check.error?.message);
 console.log(check.stdout.trim());
}
