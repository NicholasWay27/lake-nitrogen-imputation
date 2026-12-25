source("analysis.R")
s <- dget("summary.R")
stopifnot(s$n==8758, s$missing[1]==4301, all(dim(s$fits)==c(2,3,20)),all(is.finite(compare(s))))
# B = 2.5, W = 4, m = 5, so the pooled variance is 7.
a <- pool(1:5,rep(4,5))
stopifnot(abs(a["se"]^2 - 7)<1e-8, pool(c(1,1),c(4,4))["se"]==2)
set.seed(42)
stopifnot(all(draw_match(1:9,c(-10,4.2,30),1:9,k=1)==c(1,4,9)))
# End-to-end smoke test on independent synthetic numeric inputs.
x <- matrix(rnorm(2400),ncol=8,dimnames=list(NULL,names(s$missing)))
x[1:40,1] <- NA
x[21:60,3] <- NA
f <- complete_chain(x,3)
stopifnot(all(f$values[1:40,1] %in% x[-(1:40),1]), !anyNA(f$values))
u <- summarize(x,m=3,sweeps=2)
stopifnot(all(is.finite(compare(u))))
cat("Checks passed for counts, pooling, nearest donors and synthetic imputation.\n")
