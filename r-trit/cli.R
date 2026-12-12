args <- commandArgs(FALSE)
f <- sub("^--file=","",grep("^--file=",args,value=TRUE)[1])
source(file.path(dirname(normalizePath(f)),"core.R"),encoding="UTF-8")
if(!requireNamespace("jsonlite",quietly=TRUE)) stop("Install jsonlite")
p<-jsonlite::fromJSON(paste(readLines(file("stdin"),warn=FALSE,encoding="UTF-8"),collapse="\n"))
if (p$id>30) source(file.path(dirname(normalizePath(f)),"hoc","100-bai.R"), encoding="UTF-8")
r<-rt_case(p$id,p$text,p$encoded,p$decoded,p$candidates,p$converted)
# Preserve labels of classroom tables and named vectors on the JSON bridge.
rt_json <- function(x) {
  if (is.data.frame(x)) return(x)
  if (inherits(x,"table")) return(as.data.frame(x,stringsAsFactors=FALSE))
  if (is.matrix(x)) return(list(rows=rownames(x),columns=colnames(x),values=unname(x)))
  if (is.list(x)) return(lapply(x,rt_json))
  if (!is.null(names(x)) && all(nzchar(names(x))) && !anyDuplicated(names(x))) return(as.list(x))
  x
}
if (p$id>30) r <- rt_json(r)
out<-list(schema="r-trit.result/1",version="1.1.0-rc.1",id=p$id,input=p$text,converter_sha256=p$converter_sha256,backend=R.version.string,result=r)
cat(jsonlite::toJSON(out,auto_unbox=TRUE,digits=15,na="null",null="null"))
