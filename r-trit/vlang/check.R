# Rscript --vanilla r-trit/vlang/check.R [--vlang] from repository root.
here <- dirname(normalizePath(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE)[1])))
if (!exists("rt_backend")) source(file.path(here,"..","core.R"),encoding="UTF-8")
bad <- function(x) inherits(try(force(x),silent=TRUE),"try-error")
check <- function() {
  d <- 0:26
  stopifnot(identical(b27_text(d),"abcdefghijklmnopqrstuvwxyz "),
    identical(d,b27_digits(b27_text(d))), identical(b27_text(integer()),""),
    identical(b27_digits("tizb"),c(19L,8L,25L,1L)),
    identical(dim(digits_trit(integer())),c(0L,3L)),
    all(trit_digits(digits_trit(d))==d), all(crt_back(crt(0:107))==0:107),
    identical(rt_counts(integer(),0),integer()), bad(rt_counts(c(0,1),2)), bad(rt_counts(NA_integer_,2L)), bad(rt_counts(3L,2L)),
    bad(b27_digits("Tiếng")),bad(b27_text(27)),bad(digits_trit(1.3)),
    bad(digits_trit(NA_integer_)),bad(digits_trit(NA_real_)),bad(digits_trit(Inf)),bad(digits_trit(-1)),
    bad(rt_rates(matrix(1,1),matrix(1,1,2))),bad(rt_rates(matrix(1,1),matrix(NA_real_))),
    bad(rt_rms(matrix(Inf))),bad(rt_rms(1:2)),
    edit_rate(character(),character())==0, is.na(edit_rate(character(),"tôi")),
    edit_rate("tôi",character())==1,edit_rate(c("tôi","học"),"tôi")==0.5)
  set.seed(27)
  d <- sample(0:26,10000,TRUE)
  x <- sample.int(37L,10000,TRUE)
  a <- matrix(sample.int(21L,31*128,TRUE),31)
  b <- matrix(sample.int(21L,29*128,TRUE),29)
  f <- matrix(runif(320*90,-1,1),320)
  list(digits_trit(d),rt_counts(x,37),rt_rates(a,b),rt_rms(f),
       rt_rates(matrix(1:3,1),matrix(c(1,2,2,2,3,3),2)))
}
reference <- check()
stopifnot(rt_backend()=="R")
if("--vlang" %in% commandArgs(TRUE)) {
  rt_use_vlang(file.path(here,"rtrit.so"))
  stopifnot(rt_backend()=="R+Vlang", isTRUE(all.equal(reference,check(),tolerance=1e-12)))
  if(exists("rt_selftest")) rt_selftest()
  rt_use_vlang(NULL)
  stopifnot(rt_backend()=="R")
  cat("Vlang ABI 1 OK\n")
}
cat("R-Trit API OK\n")
