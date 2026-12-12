// The downloadable UTF-8 R script is also the source of the lesson text.
export const chapters = [
  ['Tiếng, ký hiệu và mã', 'tokenization n-gram trit base27 crt cvnss'],
  ['Xác suất và suy luận', 'entropy quantization markov viterbi hmm trit'],
  ['Đánh giá mô hình', 'benchmark ser cer f1 llm lls'],
  ['Unicode và trit', 'chuẩn hóa chuyển đổi mã hoán vị cvnss4.0 trit'],
  ['Tách từ và phục hồi dấu', 'segmenter word segmentation tokenization bpe'],
  ['Từ loại và thực thể', 'pos tagging ner bio named entity recognition'],
  ['Vectơ từ và Word2Vec', 'word embeddings word2vec skip-gram cbow'],
  ['Nhận dạng tiếng nói', 'speech to text stt asr tín hiệu âm thanh'],
  ['Tổng hợp tiếng nói', 'speech synthesis tts tss g2p tín hiệu âm thanh'],
  ['An toàn và kiểm chuẩn', 'bảo mật an toàn benchmark đánh giá đồ án']
];
export const levels = ['','Cơ bản','Ứng dụng','Nâng cao'];
export const pad = id => String(id).padStart(3,'0');
export const slug = id => '#bai-' + pad(id);
export const fold = s => s.toLowerCase().normalize('NFD').replace(/\p{M}/gu,'').replaceAll('đ','d');
export function parseLessons(source) {
  const pieces = source.replaceAll('\r','').split('\n# @ ').slice(1);
  if(pieces.length !== 100) throw Error('Thiếu bài trong giáo trình.');
  return pieces.map((part, index) => {
    const lines = part.split('\n');
    const [num,title,rank,repo] = lines[0].split('|');
    const id = index+1, chapter = Math.floor(index/10);
    const end = lines.indexOf('}',7);
    if (num !== pad(id) || !title || !levels[rank] || !/^[\w.-]+$/.test(repo)
      || !['?','>','>','=','+'].every((s,i)=>lines[i+1].startsWith('# '+s+' ') && lines[i+1].length>10)
      || lines[6] !== 'bai[["'+num+'"]] <- function() {' || end<10
      || !lines[end-2].startsWith('  stopifnot(') || lines[end-1]!=='  r')
      throw Error('Sai cấu trúc bài '+num);
    const [question,a,b,note,exercise] = lines.slice(1,6).map(s=>s.slice(4));
    const code = lines.slice(7,end).map(l=>l.slice(2)).join('\n');
    const keywords = fold([title,repo,question, ...chapters[chapter],num].join(' '));
    return {id,title,rank:Number(rank),repo,chapter,question,steps:[a,b],note,exercise,code,keywords,
      audio: code.includes('song <-') && code.includes('fs <-')};
  });
}
