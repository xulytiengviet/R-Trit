// Optional local verification. Arguments are paths to trusted, clean checkouts.
import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { resolve, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import assert from 'node:assert/strict';
const [b27,kifa,g2p] = process.argv.slice(2);
if (!g2p) throw Error('node r-trit/hoc/verify-ecosystem.mjs /path/B27 /path/kifa /path/B27-G2P');
const call = (...args) => JSON.parse(execFileSync(process.execPath,
  [fileURLToPath(new URL('../integrations.cjs',import.meta.url)), ...args], {encoding:'utf8'}));
const b = call('b27',b27,'tôi yêu tiếng Việt');
assert.deepEqual([b.input_bytes,b.container_bytes,b.exact],[24,65,true]);
for(const [key,words] of Object.entries({
  sinh:['viên','tôi','học'], 'tiếng':['việt','tôi','học'],
  'học':['tiếng','kỹ','tiếp'], 'Bến':['tre','tôi','học']
})) assert.deepEqual(call('kifa',kifa,key).map(x=>x.word),words);
const git = (...args)=>execFileSync('git',args,{cwd:resolve(g2p),encoding:'utf8'}).trim();
const pins = JSON.parse(readFileSync(new URL('../contract.json',import.meta.url))).revisions;
assert.equal(git('rev-parse','HEAD'),pins['B27-G2P']);
assert.equal(git('status','--porcelain','--untracked-files=no'),'');
const table = new Map(readFileSync(join(g2p,'data/phones.tsv'),'utf8').trim().split(/\r?\n/).map(row=>row.split('\t')));
assert.deepEqual(['toiy','iwy','tizb','vidf','hocr','mayj'].map(k=>table.get(k)),
  ['t̪ˈoj','ˈiɛw','t̪ˈiɛɜŋ','vˈiɛ6t̪','hˈɔ6k','mˈaɜj']);
console.log('B27, KiFa, B27-G2P • 82, 83, 98, 99 OK');
