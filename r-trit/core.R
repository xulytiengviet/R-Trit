# R-Trit v1.0 candidate: base R, no external package required for algorithms.
tokens <- function(x) {
  x <- tolower(enc2utf8(x))
  m <- gregexpr("[\\p{L}\\p{M}]+", x, perl=TRUE)
  regmatches(x,m)[[1L]]
}
entropy <- function(x) {
  if (!length(x)) return(0)
  p <- as.numeric(prop.table(table(x)))
  -sum(p*log2(p))
}
digits_trit <- function(d) {
  stopifnot(is.numeric(d), all(is.finite(d)), all(d==trunc(d)), all(d>=0 & d<=26))
  cbind(d%/%9-1, d%%9%/%3-1, d%%3-1)
}
trit_digits <- function(m) {
  stopifnot(is.matrix(m), ncol(m)==3L, all(m %in% -1:1))
  as.vector((m+1)%*%c(9,3,1))
}
crt <- function(x) cbind(x%%4,x%%27)
crt_back <- function(m) (81*m[,1]+28*m[,2])%%108
ngrams <- function(x,n=2L) {
  if(length(x)<n) return(character())
  vapply(seq_len(length(x)-n+1L),function(i) paste(x[i:(i+n-1L)],collapse=" "), "")
}
freq <- function(x) sort(table(x),decreasing=TRUE)
cosine <- function(a,b) {
  v <- union(a,b); x <- as.numeric(table(factor(a,levels=v))); y <- as.numeric(table(factor(b,levels=v)))
  den <- sqrt(sum(x*x)*sum(y*y)); if(den==0) return(0); sum(x*y)/den
}
edit_rate <- function(ref,hyp) {
  # Levenshtein over tokens, not characters.
  if(!length(ref)) return(if(!length(hyp)) 0 else NA_real_)
  prev <- 0:length(hyp)
  for(i in seq_along(ref)) {
    cur <- integer(length(hyp)+1L); cur[1]<-i
    for(j in seq_along(hyp)) cur[j+1L]<-min(cur[j]+1,prev[j+1L]+1,prev[j]+(ref[i]!=hyp[j]))
    prev<-cur
  }
  tail(prev,1)/length(ref)
}
softmax <- function(x) { z<-exp(x-max(x)); z/sum(z) }
markov <- function(docs, alpha=1) {
  xs<-lapply(docs,tokens); v<-sort(unique(unlist(xs)),method="radix")
  stopifnot(length(v)>0,alpha>0)
  m<-matrix(alpha,length(v),length(v),dimnames=list(v,v))
  for(x in xs) if(length(x)>1L) for(i in seq_len(length(x)-1L)) m[x[i],x[i+1L]]<-m[x[i],x[i+1L]]+1
  m/rowSums(m)
}
viterbi <- function(obs,A,B,pi) {
  n<-length(obs); k<-length(pi); stopifnot(n>0,all(obs %in% seq_len(ncol(B))))
  d<-matrix(-Inf,n,k); back<-matrix(1L,n,k); d[1,]<-log(pi)+log(B[,obs[1]])
  if(n>1) for(t in 2:n) for(j in seq_len(k)) {
    z<-d[t-1,]+log(A[,j]); back[t,j]<-which.max(z); d[t,j]<-max(z)+log(B[j,obs[t]])
  }
  path<-integer(n); path[n]<-which.max(d[n,])
  if(n>1) for(t in n:2) path[t-1]<-back[t,path[t]]
  list(path=path-2L,log_score=max(d[n,]))
}
f1 <- function(ref,pred) {
  tp<-sum(ref & pred); fp<-sum(!ref & pred); fn<-sum(ref & !pred)
  if(2*tp+fp+fn==0) return(0)
  2*tp/(2*tp+fp+fn)
}
docs <- c("tôi yêu tiếng việt","tôi học tiếng việt","tôi học toán","em yêu tiếng việt","em học toán","đọc sách tiếng việt")
# These are synthetic teaching examples, never claimed as GOLD or held-out model results.
rt_case <- function(id,text="",encoded="",decoded="",candidates=character(),converted=FALSE) {
  stopifnot(length(id)==1L,is.finite(id),id==trunc(id),id>=1,id<=100,
    is.character(text),length(text)==1L,nchar(text,type="bytes")<=8192)
  if (id > 30) {
    if (nzchar(text)) stop("Bài mẫu cố định dùng text rỗng")
    if (!exists("rt_lab",mode="function")) stop("Cần nạp r-trit/hoc/100-bai.R")
    return(list(answer=rt_lab(id)))
  }
  x<-tokens(text); cv<-tokens(encoded)
  a<-c(1,0,-1,1); b<-c(-1,1,0,1)
  A<-matrix(c(.8,.1,.1,.1,.8,.1,.1,.1,.8),3,byrow=TRUE)
  B<-matrix(c(.85,.1,.05,.1,.8,.1,.05,.1,.85),3,byrow=TRUE)
  require_cv<-function() if(!converted) stop("Cần converter CVNSS4.0 đúng SHA-256")
  switch(as.integer(id),
    list(syllable_like_units=length(x),tokens=x),
    list(counts=as.list(freq(x))),
    list(unique=length(unique(x)),type_token_ratio=if(length(x)) length(unique(x))/length(x) else 0),
    list(bigrams=as.list(freq(ngrams(x)))),
    list(trigrams=as.list(freq(ngrams(x,3L)))),
    {require_cv(); list(cqn=text,cvnss=encoded,canonical=decoded,exact=identical(text,decoded))},
    {require_cv(); list(cqn_bytes=nchar(text,type="bytes"),cvnss_bytes=nchar(encoded,type="bytes"),note="Payload only; excludes restoration metadata")},
    {require_cv(); list(candidates=candidates,canonical=decoded,exact=identical(text,decoded))},
    list(digits=0:26,trits=digits_trit(0:26),roundtrip=all(trit_digits(digits_trit(0:26))==0:26)),
    list(states=108,roundtrip=all(crt_back(crt(0:107))==0:107)),
    list(entropy_bits_per_unit=entropy(x)),
    {require_cv(); list(entropy_bits_per_codepoint=entropy(strsplit(encoded,"",fixed=TRUE)[[1]]))},
    list(dot=sum(a*b),matrix=matrix(a,2)%*%matrix(b,2)),
    {w<-c(-.9,-.1,0,.2,.8); q<-ifelse(abs(w)>=.3,sign(w),0); s<-mean(abs(w[q!=0]));list(trits=q,scale=s,mse=mean((w-s*q)^2))},
    {m<-markov(docs); list(vocab=rownames(m),probabilities=m,row_sums=rowSums(m))},
    {m<-markov(docs); key<-if(length(x)) tail(x,1) else "tôi"; if(!key %in% rownames(m)) stop("Ngoài từ vựng mẫu"); p<-sort(m[key,],decreasing=TRUE);list(next_units=names(p),probability=unname(p))},
    viterbi(c(1,1,2,1,1),A,B,rep(1/3,3)),
    {m<-markov(docs); z<-tokens("tôi học toán"); p<-m[cbind(match(head(z,-1),rownames(m)),match(tail(z,-1),colnames(m)))];list(perplexity=exp(-mean(log(p))),note="In-sample illustration only")},
    list(cosine=cosine(x,tokens("tôi yêu tiếng việt"))),
    {v<-sort(unique(unlist(lapply(docs,tokens))),method="radix"); list(coverage=if(length(x))mean(x %in% v) else NA_real_,oov=setdiff(x,v),note="Demo vocabulary only")},
    list(syllable_error_rate=edit_rate(tokens("tôi yêu tiếng việt"),x)),
    list(character_error_rate=edit_rate(strsplit("tôi yêu tiếng việt","",fixed=TRUE)[[1]],strsplit(text,"",fixed=TRUE)[[1]])),
    list(precision=2/3,recall=2/3,f1=f1(c(TRUE,TRUE,TRUE,FALSE),c(TRUE,TRUE,FALSE,TRUE))),
    {p<-softmax(c(2,1,-1));list(labels=c("học","yêu","đọc"),probability=p,cross_entropy=-log(p[1]))},
    {scores<-vapply(docs,function(d)cosine(x,tokens(d)),0.0);i<-order(-scores,seq_along(scores));list(documents=docs[i],scores=scores[i])},
    {p<-c(.9,.8,.3,.1);y<-c(1,0,1,0);list(brier=mean((p-y)^2),accuracy=mean((p>=.5)==y))},
    {y<-c(12,15,18,21);fit<-lm(y~I(1:4));list(coefficients=unname(coef(fit)),prediction_at_5=unname(coef(fit)[1]+5*coef(fit)[2]),r_squared=1-sum(resid(fit)^2)/sum((y-mean(y))^2))},
    {v<-c(20,22,21,19,23,25);list(mean=mean(v),sd=sd(v),ci95=unname(t.test(v)$conf.int))},
    {q<-matrix(c(20,5,8,17),2,byrow=TRUE);z<-chisq.test(q,correct=FALSE);list(chi_square=unname(z$statistic),p_value=z$p.value)},
    {v<-c(12,14,13,16,15); w<-c(10,11,11,13,12); list(baseline_ms=median(v),candidate_ms=median(w),speedup=median(v)/median(w),note="Synthetic latency, not measured benchmark")}
  )
}
rt_selftest <- function() {
  stopifnot(all(trit_digits(digits_trit(0:26))==0:26),
    all(crt_back(crt(0:107))==0:107),
    abs(entropy(c(-1,0,1))-log2(3))<1e-12,
    edit_rate(c("a","b"),c("a","c"))==.5,
    edit_rate(c("a"),character())==1,
    abs(cosine(c("a"),c("a"))-1)<1e-12,
    all(abs(rowSums(markov(docs))-1)<1e-12),
    abs(sum(softmax(c(1000,1001)))-1)<1e-12,
    rt_case(17)$path[3]==-1,
    abs(rt_case(27)$prediction_at_5-24)<1e-10)
  for(i in 1:30) {
    v<-rt_case(i,"tôi yêu tiếng việt","toiy iwy tizb vidf","tôi yêu tiếng việt",c("sẽ","soec"),TRUE)
    stopifnot(is.list(v),length(v)>0)
  }
  invisible(TRUE)
}
