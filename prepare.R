# Read eight authorized numeric fields from standard input only.
source("analysis.R")
columns <- c("median_tn","median_secchi","lake_area_ha","maxdepth","iws_ag",
             "iws_pasture","iws_total_forest","SDI")
x <- read.csv(file("stdin"),na.strings=c("","NA"))
stopifnot(identical(names(x),columns),nrow(x)==8758,all(vapply(x,is.numeric,TRUE)),
          sum(is.na(x[,1]))==4301,all(x$iws_ag>=0 & x$iws_ag<=1,na.rm=TRUE),
          all(is.finite(as.matrix(x)[!is.na(as.matrix(x))])))
out <- commandArgs(TRUE)[1]
stopifnot(!is.na(out),!file.exists(out))
s <- summarize(as.matrix(x))
writeLines(trimws(capture.output(dput(s,control="all")),which="right"),out)
