source("analysis.R")
source("figure.R")
s <- dget("summary.R")
z <- compare(s)
trace <- rowMeans(s$traces)
early <- compare(within(s, fits <- fits[,,1:10]))[3,1]
late <- compare(within(s, fits <- fits[,,11:20]))[3,1]
writeLines(c("# Nitrogen association per 10 percentage points of agricultural share",
             "", "```",trimws(capture.output(print(round(z,3))),which="right"),
             "Pooled variance components",
             trimws(capture.output(print(round(pool(s$fits[1,2,],s$fits[2,2,]),3))),which="right"),
             "Average imputed response by sweep", paste(round(trace,2),collapse=", "),
             "First and second sets of ten chains",paste(round(c(early,late),2),collapse=", "),
             "```"), "results.md")
ticks <- pretty(range(z[,3:4]),n=5)
chart("How much do missing nitrogen readings matter?",
      "Adjusted nitrogen difference per 10 percentage points of agricultural land", {
  x <- function(v) 255+(v-min(ticks))*550/diff(range(ticks))
  for(t in ticks){
    seg(x(t),115,x(t),355)
    lab(x(t),380,t,16,grey,"middle")
  }
  for(i in 1:4){
    j <- c(1,3,2,4)[i]
    y <- 143+62*(i-1)
    color <- if(i==2) teal else ink
    lab(34,y+6,c("Complete cases","Imputed","Imputed TN x 0.8","Imputed TN x 1.2")[i],18,color,bold=TRUE)
    seg(x(z[j,3]),y,x(z[j,4]),y,color,4)
    dot(x(z[j,1]),y,color,9)
    lab(886,y+6,sprintf("%.1f",z[j,1]),18,color,"end",TRUE)
  }
}, "Source units and approximate 95% intervals. Multipliers apply only to imputed nitrogen readings.")
