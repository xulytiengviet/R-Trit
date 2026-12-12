# Run from the repository root. Only --write regenerates checked-in outputs.
source("r-trit/hoc/100-bai.R", encoding="UTF-8")
stopifnot(length(bai)==100L, identical(names(bai),sprintf("%03d",1:100)))
options(width=78,digits=7)
answers <- vapply(seq_along(bai), function(i) {
  value <- tryCatch(rt_lab(i), error=function(e) stop("Bài ",i," — ",conditionMessage(e)))
  out <- capture.output(print(value))
  stopifnot(length(out)>0, all(validUTF8(out)))
  paste(sub(" +$","",out),collapse="\n")
}, "")
path <- "r-trit/hoc/ket-qua.json"
if ("--write" %in% commandArgs(TRUE)) {
  jsonlite::write_json(answers,path,pretty=TRUE)
} else {
  cached <- jsonlite::read_json(path,simplifyVector=TRUE)
  stopifnot(length(cached)==100L, all(nzchar(cached)))
  # Numeric formatting/locale can differ by platform. Use --compare on the reference build.
  if ("--compare" %in% commandArgs(TRUE)) {
    bad <- which(cached != answers)
    if (length(bad)) stop("Rebuild results for ",paste(bad,collapse=", "))
  }
}
bad_ids <- list(0,101,2.5,NA,Inf,"1",c(1,2))
stopifnot(all(vapply(bad_ids, function(x) inherits(try(rt_lab(x),silent=TRUE),"try-error"),TRUE)))
cat("100/100 • ", R.version.string, "\n",sep="")
