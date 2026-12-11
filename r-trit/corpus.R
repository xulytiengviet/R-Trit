# Process a local, already verified Vcorplus UTF-8 JSONL or JSONL.gz shard.
# Uses segmented only if requested explicitly; counts are local, not the 20M benchmark.
rt_corpus <- function(path, field="text", limit=10000L, batch=500L) {
 stopifnot(requireNamespace("jsonlite",quietly=TRUE),field %in% c("text","segmented"),limit>=1,batch>=1)
 con<-if(grepl("\\.gz$",path))gzfile(path,"rt",encoding="UTF-8") else file(path,"rt",encoding="UTF-8")
 on.exit(close(con)); n<-0L; units<-0; counts<-new.env(hash=TRUE,parent=emptyenv())
 repeat{
  lines<-readLines(con,n=min(batch,limit-n),warn=FALSE)
  if(!length(lines))break
  for(line in lines){
   obj<-jsonlite::fromJSON(line); s<-obj[[field]]
   if(!is.character(s)||length(s)!=1L) stop("Missing corpus field")
   x<-if(field=="segmented")strsplit(trimws(s),"[[:space:]]+")[[1]] else tokens(s)
   x<-x[nzchar(x)];units<-units+length(x); t<-table(x)
   for(k in names(t)) counts[[k]]<-if(is.null(counts[[k]]))as.numeric(t[[k]]) else counts[[k]]+as.numeric(t[[k]])
   n<-n+1L
  }
  if(n>=limit)break
 }
 list(records=n,units=units,counts=sort(unlist(as.list(counts)),decreasing=TRUE),field=field)
}
