# Chained equations using type-1 predictive mean matching with five donors.
# For each target find a contiguous window of the five closest observed scores.
draw_match <- function(scores, target, values, k=5L) {
  stopifnot(length(scores)==length(values), length(scores)>=k)
  idx <- order(scores, runif(length(scores)))
  a <- scores[idx]
  n <- length(a)
  boundaries <- (a[seq_len(n-k)] + a[seq_len(n-k)+k])/2
  pos <- findInterval(target,boundaries) + sample.int(k,length(target),replace=TRUE)
  values[idx[pos]]
}

update_column <- function(data, j, miss) {
  observed <- !miss
  x <- cbind(1,scale(data[,-j,drop=FALSE]))
  y <- data[observed,j]
  fit <- lm.fit(x[observed,,drop=FALSE],y)
  stopifnot(fit$rank==ncol(x))
  # Draw conditional regression coefficients including residual-scale uncertainty.
  sigma <- sqrt(sum(fit$residuals^2)/rchisq(1,fit$df.residual))
  perturb <- backsolve(qr.R(fit$qr),rnorm(ncol(x))*sigma)
  beta <- fit$coefficients + perturb[order(fit$qr$pivot)]
  draw_match(fit$fitted.values,drop(x[miss,,drop=FALSE]%*%beta),y)
}

complete_chain <- function(raw, sweeps) {
  missing <- is.na(raw)
  filled <- raw
  cols <- which(colSums(missing)>0)
  cols <- cols[order(colSums(missing)[cols])]
  for(j in cols){
    observed <- raw[!missing[,j],j]
    filled[missing[,j],j] <- sample(observed,sum(missing[,j]),replace=TRUE)
  }
  trace <- numeric(sweeps)
  for(t in seq_len(sweeps)){
    for(j in cols) filled[missing[,j],j] <- update_column(filled,j,missing[,j])
    trace[t] <- mean(filled[missing[,1],1])
  }
  stopifnot(!anyNA(filled),all(filled[!missing]==raw[!missing]))
  list(values=filled,trace=trace)
}

estimate <- function(data) {
  fit <- lm(median_tn ~ median_secchi + lake_area_ha + maxdepth + iws_ag +
            iws_pasture + iws_total_forest + SDI, data=as.data.frame(data))
  j <- "iws_ag"
  c(q=unname(coef(fit)[j])/10, u=vcov(fit)[j,j]/100)
}

pool <- function(q,u) {
  m <- length(q)
  stopifnot(m>=2, length(u)==m, all(u>0))
  w <- mean(u)
  b <- var(q)
  total <- w + (1+1/m)*b
  df <- if(b==0) Inf else (m-1)*(1+w/((1+1/m)*b))^2
  width <- qt(.975,df)*sqrt(total)
  c(estimate=mean(q),se=sqrt(total),low=mean(q)-width,high=mean(q)+width,
    within=w,between=b,df=df)
}

summarize <- function(raw,m=20L,sweeps=10L,seed=580L) {
  set.seed(seed)
  observed <- complete.cases(raw)
  records <- lapply(seq_len(m),function(i) {
    chain <- complete_chain(raw,sweeps)
    fits <- sapply(c(.8,1,1.2),function(mult) {
      x <- chain$values
      x[is.na(raw[,1]),1] <- x[is.na(raw[,1]),1]*mult
      estimate(x)
    })
    list(fits=fits,trace=chain$trace)
  })
  list(n=nrow(raw),complete=sum(observed),missing=colSums(is.na(raw)),
       baseline=estimate(raw[observed,]),fits=simplify2array(lapply(records, function(r) r$fits)),
       traces=sapply(records,function(r) r$trace))
}

compare <- function(s) {
  cc <- s$baseline
  complete <- unname(c(cc[1],sqrt(cc[2]),cc[1]+c(-1,1)*1.96*sqrt(cc[2])))
  z <- t(sapply(1:3,function(j) pool(s$fits[1,j,],s$fits[2,j,])[1:4]))
  rbind(Complete=complete,Lower=z[1,],Imputed=z[2,],Higher=z[3,])
}
