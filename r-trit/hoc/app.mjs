import {chapters,levels,pad,slug,fold,parseLessons} from './catalog.mjs';
import {startR} from './runtime.mjs';
import {showSound,clearSound} from './sound.mjs';
const $ = id => document.getElementById(id);
const make = (tag,text) => {
  const el = document.createElement(tag);
  if(text !== undefined) el.textContent = text;
  return el;
};
const paths = {
  external:'M6 18L18 6M7 6h11v11',
  book:'M12 6Q8 3 2 5V20Q8 18 12 21Q16 18 22 20V5Q16 3 12 6V21',
  chevron:'M6 9l6 6 6-6', search:'M17 17l4 4M18 10.5a7.5 7.5 0 1 1-15 0 7.5 7.5 0 1 1 15 0',
  down:'M12 3v12m-5-5 5 5 5-5M4 15v5h16v-5',
  play:'M6 4l13 8-13 8z', reset:'M4 4v6h6 M4 10a8.3 8.3 0 1 1 1.6 7',
  link:'M9 15l6-6M10 7l2-2a5 5 0 0 1 7 7l-2 2M14 17l-2 2a5 5 0 0 1-7-7l2-2',
  print:'M6 9V3h12v6M6 17H3V9h18v8h-3M6 14h12v7H6zM17 11.5h1',
  copy:'M9 9h11v12H9zM15 6V3H4v12h2',
  done:'M21.5 12a9.5 9.5 0 1 1-19 0 9.5 9.5 0 1 1 19 0M8 12l3 3 5-6'
};
function icon(el,key) {
  el.innerHTML='<svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="'+paths[key]+'"/></svg>';
  return el;
}
for(const el of document.querySelectorAll('[data-icon]')) icon(el,el.dataset.icon);

// Header diagram uses the actual alphabet and offset in lesson 40.
function diagram() {
  const trits = [...'tizb'].flatMap(ch=>{
    const d=ch.charCodeAt(0)-97;
    return [9,3,1].map(w=>Math.floor(d/w)%3-1);
  });
  const x = i=>50+i*29, y=v=>72-v*26;
  const label = (xx,yy,s,color='#bce1d9')=>'<text text-anchor="middle" fill="'+color+'" x="'+xx+'" y="'+yy+'">'+s+'</text>';
  let g='<text x="9" y="15" fill="#9de5ce">tiếng → tizb → 12 trit</text><text x="390" y="15" text-anchor="end" fill="#ffd68d">Bài 40 ↗</text>';
  for (const v of [1,0,-1]) {
    g+=label(15,y(v)+4, v>0?'+1':v);
    g+='<path stroke="#5e8a87" stroke-dasharray="3 4" d="M35 '+y(v)+'h352"/>';
  }
  for(let i=0;i<4;i++) {
    g+=label(x(3*i+1),125,'tizb'[i],'#fff');
    if(i) g+='<path d="M'+(x(i*3)-14.5)+' 31v80" stroke="#4c7473"/>';
  }
  g+='<polyline stroke="#91e4c5" stroke-width="2" fill="none" points="'+trits.map((v,i)=>x(i)+','+y(v)).join(' ')+'"/>';
  trits.forEach((v,i)=>{g+='<circle stroke="#103b3e" stroke-width="1.5" cx="'+x(i)+'" cy="'+y(v)+'" r="5.5" fill="'+['#ffca83','#f4faf7','#91e4c5'][v+1]+'"/>'});
  $('trits').innerHTML=g;
}
diagram();
const courseKey='r-trit.progress.1';
const ids = a => Array.isArray(a) ? a.filter(i=>Number.isInteger(i)&&i>0&&i<=100):[];
const done=new Set();
try{ids(JSON.parse(localStorage.getItem(courseKey))).forEach(id=>done.add(id))}catch{}
const drafts = new Map();
let book,answers,current,toastTimer;
const fileName = () => 'bai-'+pad(current.id)+'.R';
const q = () => fold($('query').value.trim());
const numericQuery = s => /^\d{1,3}$/.test(s);
const mobile = () => matchMedia('(max-width:820px)').matches;
function toast(s) {
  clearTimeout(toastTimer);
  $('toast').textContent=s;
  $('toast').hidden=false;
  toastTimer=setTimeout(()=>$('toast').hidden=true,2600);
}
function directory() {
  const search=q(), rank=Number($('level').value),state=$('state').value;
  const filtering=!!(search||rank||state!=='all');
  const match=item=> {
    if (rank && item.rank!==rank) return false;
    if (state==='todo' && done.has(item.id) || state==='done' && !done.has(item.id) || state==='audio' && !item.audio) return false;
    return numericQuery(search) ? Number(search)===item.id : search.split(/\s+/).every(k=>item.keywords.includes(k));
  };
  const results=book.filter(match);
  $('progress').value=done.size;
  $('counter').textContent=done.size+'/100 đã học';
  $('matchrow').hidden=!filtering;
  $('matches').textContent=results.length?results.length+' bài phù hợp':'Không tìm thấy bài';
  $('chapters').replaceChildren();
  chapters.forEach(([name],i)=>{
    const lessons=results.filter(x=>x.chapter===i);
    if(!lessons.length) return;
    const group=make('details');
    group.className='chapter';
    group.open=filtering||i===current.chapter;
    const title=make('summary');
    title.append(make('span',String(i+1).padStart(2,'0')),name,icon(make('i'),'chevron'));
    group.append(title);
    for(const item of lessons) {
      const a=make('a');
      a.href=slug(item.id);
      a.append(make('b',pad(item.id)),item.title);
      if(item.id===current.id) a.setAttribute('aria-current','page');
      if(done.has(item.id)) a.className='finished';
      a.onclick=()=>{if(item.id===current.id) revealLesson()};
      group.append(a);
    }
    $('chapters').append(group);
  });
  $('done').setAttribute('aria-pressed',String(done.has(current.id)));
  $('done').lastElementChild.textContent=done.has(current.id)?'Đã học':'Đánh dấu đã học';
  $('done').title=done.has(current.id)?'Bỏ đánh dấu đã học':'Đánh dấu đã học';
}
function revealLesson() {
  $('drawer').setAttribute('aria-expanded','false');
  const y=$('course').getBoundingClientRect().top;
  if(y<0 || mobile()) $('course').scrollIntoView({block:'start'});
  $('lesson').focus({preventScroll:true});
}
function references(item) {
  const refs=[[item.repo,'https://github.com/xulytiengviet/'+item.repo]];
  const base='https://github.com/keon/awesome-nlp';
  const id=item.id;
  refs.unshift(['Bài '+pad(id)+' bằng ngôn ngữ V','https://xulytiengviet.github.io/ngonnguV/#bai-'+pad(id)]);
  let note='Ví dụ minh họa bằng dữ liệu nhỏ. Dùng tài liệu liên kết để mở rộng bài.';
  if([6,7,8,12,34,36,37,40,82,83,94,98,100].includes(id)){
    refs.push(['Công thức CVNSS4.0','https://chuvietnhanh.sourceforge.net/TomGonCongThucCVNSS.htm']);
    note='Cặp mã mẫu theo converter 5.0.0-audit-safe. Lựa chọn mặc định khi giải mã phụ thuộc phiên bản.';
    if([6,7,8,12].includes(id)) refs.push(['Thử câu khác trong Studio','./r-trit/studio/'+location.search+'#'+id]);
  }
  if(id===31) refs.push(['Unicode NFC','https://www.unicode.org/reports/tr15/']);
  if(id>=51 && id<=55) refs.push(['UD Vietnamese VTB','https://universaldependencies.org/treebanks/vi_vtb/index.html'],['CoNLL-U','https://universaldependencies.org/format.html']);
  if(id>=65 && id<=68) refs.push(['Mikolov và cộng sự (2013)','https://arxiv.org/abs/1310.4546']);
  if(id===78) refs.push(['CTC · Graves và cộng sự','https://www.cs.toronto.edu/~graves/icml_2006.pdf']);
  if(id===82||id===83) refs.push(['Bảng âm vị gốc','https://github.com/xulytiengviet/B27-G2P/blob/41c727e6f26df0cf50de259ace1e0553fe2646f5/data/phones.tsv']);
  if(id===91||id===92) refs.push(['OWASP Logging','https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html']);
  if(id===93||id===94) refs.push(['R · SHA-256','https://stat.ethz.ch/R-manual/R-devel/library/tools/html/sha256sum.html']);
  if(id===94) refs.push(['RFC 2104','https://www.rfc-editor.org/rfc/rfc2104'],['RFC 4231','https://www.rfc-editor.org/rfc/rfc4231.html']);
  if([82,83,98,99].includes(id)) refs.push(['Đối chiếu dữ liệu','https://github.com/xulytiengviet/R-Trit/blob/main/r-trit/hoc/verify-ecosystem.mjs']);
  const anchors=['tokenization-morphology-and-segmentation','language-models-for-nlp','evaluation-and-benchmarks','tokenization-morphology-and-segmentation','tokenization-morphology-and-segmentation',id<56?'pos-tagging-and-dependency-parsing':'named-entity-recognition-and-information-extraction','text-embeddings','speech-and-text','speech-and-text','evaluation-and-benchmarks'];
  refs.push(['awesome-nlp',base+'#'+anchors[item.chapter]]);
  $('links').replaceChildren(...refs.map(([label,url])=>{
    const link=make('a',label);
    link.append(icon(make('i'),'external'));
    link.href=url;
    return link;
  }));
  $('provenance').textContent=note;
}
function lineNumbers() {
  const count=$('code').value.split('\n').length;
  $('lines').textContent=Array.from({length:count},(_,i)=>i+1).join('\n');
  $('lines').scrollTop=$('code').scrollTop;
}
function fillCode(code) {
  $('code').value=code;
  $('code').style.height=(Math.min(20,code.split('\n').length)*24+12)+'px';
  $('code').scrollTop=0;
  $('code').scrollLeft=0;
  $('lines').style.height=$('code').style.height;
  lineNumbers();
}
function updateLesson(initial=false) {
  const m=location.hash.match(/^#bai-(\d{1,3})$/);
  const item=book[(m?+m[1]:1)-1]||book[0];
  if(!initial && (location.hash==='#muc-luc'||location.hash==='#lesson')) return;
  if(busy) stopR();
  clearSound();
  current=item;
  document.title='Bài '+pad(item.id)+' · '+item.title+' | R-Trit';
  $('crumb').textContent='Chương '+(item.chapter+1)+' / '+chapters[item.chapter][0];
  $('number').textContent='Bài '+pad(item.id);
  $('difficulty').textContent=levels[item.rank];
  $('difficulty').dataset.rank=item.rank;
  $('audioTag').hidden=!item.audio;
  for(const field of ['title','question','note','exercise']) $(field).textContent=item[field];
  $('steps').replaceChildren(...item.steps.map(s=>make('li',s)));
  $('filename').textContent=fileName();
  $('expected').textContent=answers[item.id-1].trimEnd();
  $('sample').open=true;
  $('live').hidden=true;
  $('status').textContent=item.audio?'Chạy mã để nghe và tải sóng thử do R tạo.':'Khi đổi dữ liệu, hãy kiểm tra lại điều kiện stopifnot của bài mẫu.';
  fillCode(drafts.get(item.id)??item.code);
  for(const [id,next] of [['prev',item.id-1],['next',item.id+1]]) {
    const a=$(id);
    a.hidden=!book[next-1];
    if(a.hidden) continue;
    a.href=slug(next);
    a.textContent=id==='prev'?'← Bài '+pad(next):'Bài '+pad(next)+' →';
    a.title=book[next-1].title;
  }
  references(item);
  directory();
  if(!initial) revealLesson();
  const active=$('chapters').querySelector('[aria-current]');
  if(active&&!mobile()) {
    const aside=$('muc-luc');
    const dy=active.getBoundingClientRect().top-aside.getBoundingClientRect().top;
    if(dy<0||dy>aside.clientHeight-active.offsetHeight) aside.scrollTop+=dy-aside.clientHeight*.55;
  }
}

let runtime=null,busy=false,generation=0;
function working(value) {
  busy=value;
  $('run').disabled=value;
  $('run').lastElementChild.textContent=value?'Đang chạy…':'Chạy mã';
  $('stop').hidden=!value;
  $('code').readOnly=value;
  $('reset').disabled=value;
}
function stopR() {
  generation++;
  runtime?.close();
  runtime=null;
  working(false);
  $('output').textContent='Đã dừng. Lần chạy tới sẽ khởi tạo lại R.';
  $('engine').textContent='WebR 0.6.0';
}
async function run() {
  if(busy) return;
  const source=$('code').value;
  const turn=++generation;
  working(true);
  clearSound();
  $('live').hidden=false;
  $('live').classList.remove('error');
  $('output').textContent=runtime?'Đang tính…':'Đang tải WebR cho lần chạy đầu tiên…';
  $('live').scrollIntoView({block:'nearest'});
  try {
    if(!runtime) {
      const worker=await startR();
      if(turn!==generation) {worker.close();return}
      runtime=worker;
    }
    const w=runtime;
    $('engine').textContent=await w.evalRString('paste("R", getRversion(), "· WebR")');
    if(turn!==generation)return;
    // Only the student's editor runs code. No URL, progress, or agent input is evaluated.
    const code='local({\n.rt_output <- capture.output({\n'+source+'\n})\n'+
      (current.audio? 'if (exists("song",inherits=FALSE) && exists("fs",inherits=FALSE)) {\n'+
      'stopifnot(is.numeric(song),length(song)>0,length(song)<=480000,all(is.finite(song)),length(fs)==1,fs>=8000,fs<=96000)\n'+
      '.rt_audio <<- c(fs, song)\n}\n':'')+
      'paste(head(.rt_output,500), collapse="\\n")\n})';
    if(current.audio) await w.evalRVoid('.rt_audio <- numeric()');
    const result=await w.evalRString(code);
    if(turn!==generation)return;
    $('output').textContent=result.trimEnd()||'Đã chạy xong. Hãy dùng print() để hiển thị giá trị.';
    if(current.audio) {
      const audio=await w.evalRRaw('.rt_audio','number[]');
      if(turn!==generation)return;
      if(audio.length>1) showSound(audio[0],audio.slice(1),pad(current.id));
    }
    $('sample').open=source!==current.code;
    $('live').scrollIntoView({block:'nearest'});
  } catch(error) {
    if(turn!==generation) return;
    $('live').classList.add('error');
    $('output').textContent=runtime?'R báo lỗi. Nếu đã đổi dữ liệu, hãy sửa điều kiện kiểm tra tương ứng.\n'+error.message:
      'Chưa tải được WebR. Bạn có thể thử lại, đọc kết quả mẫu hoặc tải tệp R để chạy ngoại tuyến.\n'+error.message;
  } finally { if(turn===generation) working(false) }
}
async function copy(value) {
  try {await navigator.clipboard.writeText(value);toast('Đã sao chép')}
  catch {window.prompt('Sao chép nội dung bên dưới',value)}
}
function printBook(items) {
  const pages=items.map(item=>{
    const page=make('section');
    const ol=make('ol');
    ol.append(...item.steps.map(t=>make('li',t)));
    page.append(make('small','R-TRIT   /   CHƯƠNG '+(item.chapter+1)+'   /   BÀI '+pad(item.id)+'   •   '+levels[item.rank]),
      make('h2',item.title),make('p',item.question),make('h3','Lời giải từng bước'),ol,
      make('pre',item.code),make('h3','Kết quả mẫu · R 4.5.0'),make('pre',answers[item.id-1].trimEnd()),
      make('p',item.note),make('h3','Tự luyện'),make('p',item.exercise));
    const link=make('a','Long Ngo · R-Trit  /  xulytiengviet/'+item.repo+'  /  Bài '+pad(item.id)+' trên web');
    // Chromium drops same-document hash links on paper when the live editor is hidden.
    const target=new URL('https://xulytiengviet.github.io/R-Trit/');
    if(target.origin===location.origin && !location.search) target.search='?from=print';
    target.hash=slug(item.id);
    link.href=target.href;
    page.append(link);
    return page;
  });
  if(items.length>1) document.title='R-Trit · 100 bài thực hành xử lý tiếng Việt với R';
  $('papers').replaceChildren(...pages);
  document.body.classList.add('printing');
}
window.addEventListener('beforeprint',()=>{if(current&&!$('papers').childElementCount)printBook([current])});
window.addEventListener('afterprint',()=>{
  if(current) document.title='Bài '+pad(current.id)+' · '+current.title+' | R-Trit';
  document.body.classList.remove('printing');
  $('papers').replaceChildren();
});
$('guide').onclick=()=>$('help').showModal();
$('printall').onclick=()=>{$('help').close();printBook(book);window.print()};
$('print').onclick=()=>{printBook([current]);window.print()};
$('drawer').onclick=()=>$('drawer').setAttribute('aria-expanded',String($('drawer').getAttribute('aria-expanded')!=='true'));
$('done').onclick=()=>{
  if(done.has(current.id)) done.delete(current.id);else done.add(current.id);
  try {localStorage.setItem(courseKey,JSON.stringify([...done]))}
  catch {toast('Tiến độ chỉ lưu trong lần mở trang này.')}
  directory();
};
$('hide').onclick=()=>{
  $('solution').hidden=!$('solution').hidden;
  $('hide').textContent=$('solution').hidden?'Xem lời giải':'Ẩn lời giải';
  $('hide').setAttribute('aria-expanded',String(!$('solution').hidden));
};
$('copy').onclick=()=>copy($('code').value);
$('copylink').onclick=()=>copy(new URL(slug(current.id),location.href).href);
$('single').onclick=()=>{
  const a=make('a');
  a.href=URL.createObjectURL(new Blob(['# R-Trit · '+current.title+'\n# '+current.question+'\n'+$('code').value+'\n'],{type:'text/plain;charset=utf-8'}));
  a.download=fileName();
  a.click();
  setTimeout(()=>URL.revokeObjectURL(a.href),1000);
};
$('reset').onclick=()=>{
  drafts.delete(current.id);
  fillCode(current.code);
  clearSound();
  $('live').hidden=true;
  $('sample').open=true;
  toast('Đã khôi phục mã mẫu');
};
$('code').oninput=()=>{
  drafts.set(current.id,$('code').value);
  lineNumbers();
  $('live').hidden=true;
  clearSound();
  $('sample').open=true;
};
$('code').onscroll=()=>{$('lines').scrollTop=$('code').scrollTop};
new ResizeObserver(()=>{$('lines').style.height=$('code').clientHeight+'px'}).observe($('code'));
$('code').onkeydown=e=>{if(e.key==='Enter'&&(e.ctrlKey||e.metaKey)){e.preventDefault();run()}};
$('run').onclick=run;
$('stop').onclick=stopR;
$('query').oninput=$('level').onchange=$('state').onchange=directory;
$('clear').onclick=()=>{
  $('query').value='';
  $('level').value='0';
  $('state').value='all';
  directory();
};
async function get(name) {
  const res=await fetch(new URL(name,import.meta.url));
  if(!res.ok) throw Error(name+' · HTTP '+res.status);
  return res.text();
}
try {
  $('printall').disabled=true;
  const [source,cache]=await Promise.all([get('100-bai.R'),get('ket-qua.json')]);
  book=parseLessons(source);
  answers=JSON.parse(cache);
  if(answers.length!==book.length) throw Error('Thiếu kết quả mẫu');
  $('course').hidden=false;
  $('loading').hidden=true;
  $('printall').disabled=false;
  if(new URLSearchParams(location.search).has('local'))$('studio').href+='?local';
  updateLesson(true);
  window.addEventListener('hashchange',()=>updateLesson());
} catch(e) {
  $('loading').hidden=false;
  $('loading').textContent='Chưa mở được giáo trình. Tải tệp R ở đầu trang hoặc thử tải lại. '+e.message;
}
