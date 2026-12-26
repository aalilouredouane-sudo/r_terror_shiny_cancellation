library(data.table)
for (f in commandArgs(TRUE)) { e <- new.env(); load(f, e); s <- e$PTF$SITE
  cat(sprintf("%-60s class=%-9s values=%s  MULTISITE==TRUE: %d sites\n", sub(".*test_campaigns/","",dirname(f)), class(s$MULTISITE)[1],
      paste(names(table(s$MULTISITE)), table(s$MULTISITE), sep="x", collapse=" "), nrow(s[MULTISITE==TRUE]))) }
