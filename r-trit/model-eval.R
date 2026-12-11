# Compare paired reference/prediction outputs exported by any LLM or LLS.
# JSONL: id, reference, baseline, candidate. Inputs are CQN, not model-specific token IDs.
args<-commandArgs(TRUE)
if(length(args)!=1L) stop("Usage: Rscript r-trit/model-eval.R predictions.jsonl")
f<-sub("^--file=","",grep("^--file=",commandArgs(FALSE),value=TRUE)[1])
source(file.path(dirname(normalizePath(f)),"core.R"),encoding="UTF-8")
stopifnot(requireNamespace("jsonlite",quietly=TRUE))
con<-file(args[1],"rt",encoding="UTF-8")
lines<-readLines(con,n=10001L,warn=FALSE);close(con)
stopifnot(length(lines)>0,length(lines)<=10000L)
rows<-lapply(lines,jsonlite::fromJSON)
valid<-function(x)all(vapply(c("id","reference","baseline","candidate"),function(k)is.character(x[[k]])&&length(x[[k]])==1L&&!is.na(x[[k]])&&nchar(x[[k]],type="bytes")<=8192,TRUE))
stopifnot(all(vapply(rows,valid,TRUE)),!anyDuplicated(vapply(rows,function(x)x$id,"")))
chars<-function(x)strsplit(x,"",fixed=TRUE)[[1]]
# edit_rate is normalized; multiply back to count. Empty refs excluded explicitly, not silently scored.
make<-function(r,unit){
 ref<-unit(r$reference);stopifnot(length(ref)>0)
 c(n=length(ref),base=round(edit_rate(ref,unit(r$baseline))*length(ref)),cand=round(edit_rate(ref,unit(r$candidate))*length(ref)),
   exact_base=as.integer(identical(r$reference,r$baseline)),exact_cand=as.integer(identical(r$reference,r$candidate)))
}
compute<-function(unit){
 m<-t(vapply(rows,make,numeric(5),unit=unit))
 point<-function(i){s<-colSums(m[i,,drop=FALSE]);c(baseline=s["base"]/s["n"],candidate=s["cand"]/s["n"],delta=(s["cand"]-s["base"])/s["n"])}
 p<-point(seq_len(nrow(m)))
 set.seed(20261211)
 boots<-replicate(1000,point(sample.int(nrow(m),replace=TRUE))[[3]])
 list(baseline=unname(p[1]),candidate=unname(p[2]),delta=unname(p[3]),paired_bootstrap_ci95=unname(quantile(boots,c(.025,.975))),
      exact_baseline=mean(m[,"exact_base"]),exact_candidate=mean(m[,"exact_cand"]))
}
out<-list(schema="r-trit.paired-eval/1",records=length(rows),seed=20261211,bootstrap_replicates=1000,
          source_md5=unname(tools::md5sum(args[1])),syllable_error=compute(tokens),character_error=compute(chars),
          limitation="Bootstrap assumes independent records; use document-level resampling for clustered corpus. No training or split verification.")
cat(jsonlite::toJSON(out,auto_unbox=TRUE,digits=12,pretty=TRUE),"\n")
