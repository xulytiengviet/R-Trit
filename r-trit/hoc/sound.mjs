const $ = id => document.getElementById(id);
let wav='';
export function clearSound(){
  $('sound').hidden=true;
  $('player').pause();
  if(wav){
    $('player').removeAttribute('src');
    $('wav').removeAttribute('href');
    URL.revokeObjectURL(wav);
    wav='';
  }
}
// Single-channel little-endian PCM from the samples just computed in R.
export function showSound(rate,samples,id){
  clearSound();
  rate=Math.round(rate);
  const size=samples.length*2, buffer=new ArrayBuffer(44+size);
  const v=new DataView(buffer);
  const str=(i,s)=>[...s].forEach((c,j)=>v.setUint8(i+j,c.charCodeAt(0)));
  const u16=(i,x)=>v.setUint16(i,x,true);
  const u32=(i,x)=>v.setUint32(i,x,true);
  str(0,'RIFF');u32(4,36+size);str(8,'WAVEfmt ');u32(16,16);
  u16(20,1);u16(22,1);u32(24,rate);u32(28,2*rate);u16(32,2);u16(34,16);
  str(36,'data');u32(40,size);
  samples.forEach((x,i)=>v.setInt16(44+2*i,Math.round(32767*Math.max(-1,Math.min(1,x))),true));
  wav=URL.createObjectURL(new Blob([buffer],{type:'audio/wav'}));
  $('player').src=wav;
  $('player').volume=.3;
  $('wav').href=wav;
  $('wav').download='r-trit-'+id+'.wav';
  const canvas=$('wave'), ctx=canvas.getContext('2d');
  const {width:w,height:h}=canvas;
  ctx.clearRect(0,0,w,h);
  ctx.fillStyle='#16765e';
  const ratio=samples.length/w;
  for(let i=0;i<w;i++){
    const group=samples.slice(Math.floor(i*ratio),Math.ceil((i+1)*ratio));
    const top=Math.max(...group),low=Math.min(...group);
    ctx.fillRect(i,(1-top)*h/2,1,Math.max(1,(top-low)*h/2));
  }
  $('sound').hidden=false;
}
