import { readFileSync, writeFileSync } from 'node:fs';
import assert from 'node:assert/strict';
import { parseLessons, fold } from './catalog.mjs';
const path = name => new URL(name,import.meta.url);
const source = readFileSync(path('100-bai.R'),'utf8');
const book = parseLessons(source);
const cases = JSON.parse(readFileSync(path('../cases.json')));
const expected = [...cases.slice(0,30), ...book.slice(30).map(({id,title})=>({id,title,input:'',converter:false,fixed:true}))];
if(process.argv.includes('--write')) writeFileSync(path('../cases.json'), JSON.stringify(expected,null,2)+'\n');
else assert.deepEqual(cases,expected);
for(const field of ['title','question','exercise','code'])
  assert.equal(new Set(book.map(x=>x[field])).size,100);
assert.equal(fold('Đồng bằng Sông Cửu Long'),'dong bang song cuu long');
assert.deepEqual(book.filter(x=>x.audio).map(x=>x.id),[71,72,73,74,75,76,85,86,87,88]);
if (process.argv.includes('--webr')) {
  const {WebR} = await import('webr');
  const runtime = new WebR();
  try {
    await runtime.init();
    for (const item of book) {
      try {
        await runtime.evalRVoid('local({\n'+item.code+'\n'+(item.audio?
          'stopifnot(length(song)>0, fs>=8000, max(abs(song))<=1, all(is.finite(song)))':'')+'\n})');
      } catch(e) {throw Error('Bài '+item.id+': '+e.message)}
    }
    console.log('100/100 WebR',await runtime.evalRString('R.version.string'));
  } finally {runtime.close()}
}
console.log('Lesson catalog OK');
