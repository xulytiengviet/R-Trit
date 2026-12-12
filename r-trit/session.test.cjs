const assert=require('node:assert/strict');
const {cases,createSession,run}=require('./bridge.cjs');
async function test(){
 const vlang=process.argv.includes('--vlang'), s=createSession({vlang});
 const ref=createSession();
 try{
  for(const item of cases.filter(x=>!x.converter || process.env.CVNSS_CONVERTER)){
   const [r,n]=await Promise.all([ref.run(item.id,item.input),s.run(item.id,item.input)]);
   assert.equal(n.engine,vlang?'R+Vlang':'R');
   assert.deepEqual({...n,engine:r.engine},r);
  }
  await assert.rejects(s.run(16,'qxyz'));
  await assert.rejects(s.run(0,''));
  const [a,b]=await Promise.all([s.run(21,'tôi\nyêu việt'),s.run(9,'')]);
  assert.deepEqual(a,run(21,'tôi\nyêu việt',{vlang}));
  assert.equal(b.result.roundtrip,true);
  console.log('Session and single call agree',a.engine);
 }finally{s.close();ref.close()}
 await assert.rejects(s.run(1,''));
}
test().catch(e=>{console.error(e);process.exitCode=1});
