'use strict';
const assert=require('node:assert/strict'),{prepare,cases,converter}=require('./bridge.cjs');
assert.equal(cases.length,100); assert.deepEqual(cases.map(x=>x.id),Array.from({length:100},(_,i)=>i+1));
assert.throws(()=>prepare(101,''));
assert.throws(()=>prepare(31,'ignored text'));
assert.equal(prepare(100,'').id,100);
assert.throws(()=>prepare(0,''));assert.throws(()=>prepare(6,'tôi'));assert.throws(()=>prepare(1,'x'.repeat(8193)));
assert.equal(prepare(1,'tôi').text,'tôi');
if(process.env.CVNSS_CONVERTER){
 const c=converter();assert.equal(prepare(6,'tôi yêu tiếng việt',c).encoded,'toiy iwy tizb vidf');
 assert.deepEqual(prepare(8,'sẽ',c).candidates,['sẽ','soec']);
 assert.equal(prepare(6,'oà',c).decoded,'òa');
 for(const [code,options] of Object.entries({ed:['ề','oet'],es:['ẽ','oec'],od:['ồ','oat'],of:['ộ','oap'],os:['õ','oac'],oal:['òa','oà']})){
  assert.deepEqual(c.candidatesForWord(code),options);
  assert.equal(c.fromCvss(code).cqn,options[0]);
  for(const opt of options)assert.equal(c.fromCqn(opt).cvss,code);
 }
 assert.equal(c.fromCqn('tôi soec học').cvss,'toiy ses hocr');
 assert.equal(c.fromCqn('tôi yêu tiếng Việt').cvss,'toiy iwy tizb Vidf');
 console.log('Authorized converter integration passed');
}else console.log('SKIP private converter integration; public fixtures only');
console.log('Bridge tests passed');
