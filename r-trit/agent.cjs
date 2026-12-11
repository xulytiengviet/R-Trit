'use strict';
// Local JSON-lines tool: model calls a typed operation; never evaluates arbitrary R.
const readline=require('node:readline'),{run,cases}=require('./bridge.cjs');
const rl=readline.createInterface({input:process.stdin,crlfDelay:Infinity});
rl.on('line',line=>{try{
 if(Buffer.byteLength(line)>16384)throw Error('Request too large');
 const p=JSON.parse(line);if(p.method==='capabilities'){console.log(JSON.stringify({schema:'r-trit.capabilities/1',cases}));return;}
 if(p.method!=='calculate'||!Number.isInteger(p.id)||typeof p.text!=='string')throw Error('Invalid method or arguments');
 console.log(JSON.stringify(run(p.id,p.text)));
}catch(e){console.log(JSON.stringify({schema:'r-trit.error/1',error:e.message}));}});
