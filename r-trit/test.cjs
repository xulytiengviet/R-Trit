'use strict';
const assert=require('node:assert/strict'),{prepare,cases,converter}=require('./bridge.cjs');
assert.equal(cases.length,30); assert.deepEqual(cases.map(x=>x.id),Array.from({length:30},(_,i)=>i+1));
assert.throws(()=>prepare(0,''));assert.throws(()=>prepare(6,'tôi'));assert.throws(()=>prepare(1,'x'.repeat(8193)));
assert.equal(prepare(1,'tôi').text,'tôi');
if(process.env.CVNSS_CONVERTER){
 const c=converter();assert.equal(prepare(6,'tôi yêu tiếng việt',c).encoded,'toiy iwy tizb vidf');
 assert.deepEqual(prepare(8,'sẽ',c).candidates,['sẽ','soec']);
 assert.equal(prepare(6,'oà',c).decoded,'òa');
 console.log('Authorized converter integration passed');
}else console.log('SKIP private converter integration; public fixtures only');
console.log('Bridge tests passed');
