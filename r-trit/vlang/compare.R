# Run from R-Trit repo root after bash r-trit/vlang/build.sh
source("r-trit/core.R", encoding="UTF-8")
set.seed(27)
d <- sample(0:26, 1e6, TRUE)
x <- sample.int(3000, 1e6, TRUE)
f <- matrix(runif(320*3000,-1,1),320)
a <- matrix(sample.int(128,32*64,TRUE),32)
b <- matrix(sample.int(128,32*64,TRUE),32)
tests <- list(trit=function() digits_trit(d), counts=function() rt_counts(x,3000),
              rms=function() rt_rms(f), edits=function() rt_rates(a,b))
ref <- lapply(tests,function(fun) fun())
rt_use_vlang("r-trit/vlang/rtrit.so")
native <- .rt$api
stopifnot(isTRUE(all.equal(ref,lapply(tests,function(fun) fun()),tolerance=1e-12)))
measure <- function(i,api) {
  .rt$api <- api
  fun <- tests[[i]]
  n <- if(i==4) { if(is.null(api)) 4L else 256L } else 10L
  1000*system.time(for(j in seq_len(n)) fun(),gcFirst=TRUE)[["elapsed"]]/n
}
results <- lapply(seq_along(tests),function(i) {
  t <- replicate(7,{
    order <- sample(1:2)
    vapply(order,function(k) measure(i,list(NULL,native)[[k]]),0.0)[order]
  })
  data.frame(task=names(tests)[i],R_ms=median(t[1,]),R_Vlang_ms=median(t[2,]))
})
print(do.call(rbind,results),row.names=FALSE)
