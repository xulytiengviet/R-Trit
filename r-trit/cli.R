args <- commandArgs(FALSE)
f <- sub("^--file=","",grep("^--file=",args,value=TRUE)[1])
source(file.path(dirname(normalizePath(f)),"core.R"),encoding="UTF-8")
if(!requireNamespace("jsonlite",quietly=TRUE)) stop("Install jsonlite")
here <- dirname(normalizePath(f))
if ("--vlang" %in% commandArgs(TRUE)) rt_use_vlang(file.path(here,"vlang","rtrit.so"))
# Preserve labels of classroom tables and named vectors on the JSON bridge.
rt_json <- function(x) {
  if (is.data.frame(x)) return(x)
  if (inherits(x,"table")) return(as.data.frame(x,stringsAsFactors=FALSE))
  if (is.matrix(x)) return(list(rows=rownames(x),columns=colnames(x),values=unname(x)))
  if (is.list(x)) return(lapply(x,rt_json))
  if (!is.null(names(x)) && all(nzchar(names(x))) && !anyDuplicated(names(x))) return(as.list(x))
  x
}
reply <- function(line) {
  p <- jsonlite::fromJSON(line)
  if (p$id>30 && !exists("rt_lab",mode="function")) source(file.path(here,"hoc","100-bai.R"),encoding="UTF-8")
  r <- rt_case(p$id,p$text,p$encoded,p$decoded,p$candidates,p$converted)
  if (p$id>30) r <- rt_json(r)
  out <- list(schema="r-trit.result/1",version="1.2.0",id=p$id,input=p$text,
              converter_sha256=p$converter_sha256,backend=R.version.string,engine=rt_backend(),result=r)
  jsonlite::toJSON(out,auto_unbox=TRUE,digits=15,na="null",null="null")
}
con <- file("stdin","r",encoding="UTF-8")
if ("--session" %in% commandArgs(TRUE)) {
  repeat {
    line <- readLines(con,n=1L,warn=FALSE)
    if(!length(line)) break
    result <- tryCatch(reply(line),error=function(e)
      jsonlite::toJSON(list(error=conditionMessage(e)),auto_unbox=TRUE))
    cat(result,"\n",sep="")
    flush(stdout())
  }
} else cat(reply(paste(readLines(con,warn=FALSE),collapse="\n")))
close(con)
