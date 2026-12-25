

#__________________________________trace.scenarios______________________________________
# Description:	This function create a graph 
# Arguments:	tab_OEP: 	the OEP with column 1 being the Return Period, column2 the amount, column3 1-OEP(x)
#						threshold: 	the threshold value
#						freq:	 		the frequency distribution
# Value:			returns mu, sigma and the error
#_____________________________________________________________________________________

trace.scenarios <- function (scenarios,LoB) 
{
  rp_max <- max(scenarios[, "Return.Period"])
  ecart <- rp_max*0.025
  xmin <- 0
  xmax <- rp_max+200
  ymin <- 0
  ymax <- max(scenarios[, "Amount"])*1.5
  
  # For AoC : new folders for outputs
  jpeg(paste(global_output,paste0("/Outputs/2.Severity/Supp_",id_run,"/Scenarios_"),LoB,".jpeg",sep=""), width=800, height=600, units="px", quality=100)
  
  plot(0, 0, type='n', xlim=c(0,rp_max), ylim=c(ymin,ymax), xlab="Return Period", ylab="Loss Amount", main="OEP")
  points(scenarios[, "Return.Period"]+ ecart, scenarios[, "Amount"], type="p", lwd=4, col="red", pch=as.character(scenarios[, "id"]))
  points(scenarios[, "Return.Period"], scenarios[, "Amount"], type="p", lwd=2, col="blue", pch="+")
  legend(x="bottomright", paste(scenarios[, "id"]," : ",scenarios[, "Scenario.Title"]," (",scenarios[ , "Return.Period"],"y r.p.)",sep=""), cex=1.1)
  
  dev.off()
  
  # For AoC : new folders for outputs
  unlink(paste0(global_output,paste0("/Outputs/2.Severity/Supp_",id_run,"/Scenarios.jpeg")))
  
  # For AoC : new folders for outputs
  file.copy(from=paste(global_output,paste0("/Outputs/2.Severity/Supp_",id_run,"/Scenarios_"),LoB,".jpeg",sep=""),to=paste0(global_output,paste0("/Outputs/2.Severity/Supp_",id_run,"/Scenarios.jpeg")))
  
}



#__________________________________trace.fitted.models___________________________________
# Description:	This functions fit a LogNormal severity for a given OEP, Frequency
# Arguments:	tab_OEP: 	the OEP with column 1 being the Return Period, column2 the amount, column3 1-OEP(x)
#						threshold: 	the threshold value
#						freq:	 		the frequency distribution
# Value:			returns mu, sigma and the error
#_____________________________________________________________________________________

trace.fitted.models <- function (tab_OEP, fits, len_fits, N,LoB)
{
  ind_failed_fits <- unlist(lapply(fits,function(l){l$'Share_losses_above_PML'=="Error"}))
  fits <- fits[!ind_failed_fits]
  len_fits <- len_fits-sum(ind_failed_fits)
  
  #  v_corr.loss <- c("RTPareto", "GPareto", "Weibull", "lnorm", "Custom", "orange", "blue", "purple", "black", "red")
  v_corr.loss <- c("RTPareto", "GPareto", "Weibull", "lnorm",  "orange", "blue", "purple", "black")
  xmin <- 2
  xmax <- 2000
  
  x <- seq(xmin,xmax,length=N)
  fx <- array(0, dim=c(len_fits,N))
  nb_points <- length(tab_OEP[,4])
  ymin <- 0
  ymax <- 0
  
  for(i in 1:len_fits)
  {
    for(j in 1:N)
      fx[i,j] <- OEP_builder(fits[[i]]$Freq, fits[[i]]$Sev, x[j])
  }
  
  ymax <- max(tab_OEP[, "Amount"])*1.2
  
  #################### For AoC : new folders for outputs
  jpeg(paste(global_output,paste0("/Outputs/2.Severity/Supp_",id_run,"/fitted_models_"),LoB,".jpeg",sep=""),width=800, height=800,units="px", quality=300)
  
  #	op <- par(mfrow = c(2, 1))
  op <- par(mfrow = c(1, 1))
  #	plot(0, 0, type='n', xlim=c(xmin, xmax), ylim=c(ymin,ymax), xlab="Return Period - Classic scale", ylab="Loss Amount")
  #	for(i in 1:len_fits) lines(x, fx[i,], lwd=1, col=eval(v_corr.loss[which(v_corr.loss==get.name(fits[[i]]$Sev))+5]), lty=1)
  
  #	points(tab_OEP[, "Return.Period"], tab_OEP[, "Amount"], type="p", lwd=2, col="red")
  
  if (get.name(fits[[1]]$Freq, type="class")=="Poisson")
  {
    #	tmp <- c( "ParetoRT-Poisson", "Generalized Pareto-Poisson ", "Weibull-Poisson", "Lognormal-Poisson", "Custom-Poisson")
    tmp <- c( "ParetoRT-Poisson", "Generalized Pareto-Poisson ", "Weibull-Poisson", "Lognormal-Poisson")
  }
  else if (get.name(fits[[1]]$Freq, type="class")=="NegBin")
  {
    #	tmp <- c("ParetoRT-NB", "Generalized Pareto-NB ", "Weibull-NB", "Lognormal-NB", "Custom-NB")
    tmp <- c("ParetoRT-NB", "Generalized Pareto-NB ", "Weibull-NB", "Lognormal-NB")
  }
  #	legend(x="bottomright", tmp, cex=0.7, lty=c(1,1,1,1,1), col=c("orange","blue","purple","black", "red")) 
  
  plot(0, 0, type='n', xlim=c(xmin, xmax), ylim=c(ymin,ymax), xlab="Return Period - Log scale", ylab="Loss Amount", log='x')
  for(i in 1:len_fits) lines(x, fx[i,], lwd=1, col=eval(v_corr.loss[which(v_corr.loss==get.name(fits[[i]]$Sev))+4]), lty=1)
  
  points(tab_OEP[, "Return.Period"], tab_OEP[, "Amount"], type="p", lwd=2, col="red")
  legend(x="bottomright", tmp, cex=0.7, lty=c(1,1,1,1,1), col=c("orange","blue","purple","black", "red")) 
  #par(op)
  title(main=`if`(get.name(fits[[1]]$Freq)=="Poisson", "Composed distribution functions of the maximum \n Poisson model", "Composed distribution functions of the maximum \n Negative binomial model"))
  
  
  dev.off()
  
  #################### For AoC : new folders for outputs
  unlink(paste0(global_output,paste0("/Outputs/2.Severity/Supp_",id_run,"/fitted_models.jpeg")))
  
  #################### For AoC : new folders for outputs
  file.copy(from=paste(global_output,paste0("/Outputs/2.Severity/Supp_",id_run,"/fitted_models_"),LoB,".jpeg",sep=""),to=paste0(global_output,paste0("/Outputs/2.Severity/Supp_",id_run,"/fitted_models.jpeg")))
  
}

