
# creates individual lob main variable
LoB_tmp<-list(LoB=NA,Scenarios=NA,Threshold=NA,PML=NA,Miss_factor=NA)

# gathers individual lob input paramters
LoB_tmp$LoB<-lob_names_fit[LoB_step1]
LoB_tmp$Threshold<-I.Severity$Scenarios$Scenarios1[LoB_step1,"Threshold"]
LoB_tmp$PML<-I.Severity$Scenarios$Scenarios1[LoB_step1,"Limit"]
LoB_tmp$Miss_factor<-   I.Main$MLScenarios$Miss_factors[match(lob_names_fit , I.Main$MLScenarios$Miss_factors[,1]), 2] [LoB_step1]

# prepare individual lob severity parameters
tmp<-setdiff(colnames(I.Severity$Scenarios$Scenarios1),c("Threshold","Limit","MissFactor","LoBName"))
LoB_tmp$Scenarios<-I.Severity$Scenarios$Scenarios1[LoB_step1,tmp]
LoB_tmp$Scenarios<-data.frame(matrix(as.numeric(LoB_tmp$Scenarios),2,2,byrow=TRUE,dimnames=list(NULL,c("Return.Period","Amount"))))
LoB_tmp$Scenarios<-cbind(id=1:2,Scenario.Title=paste("s",1:2,sep=""),LoB_tmp$Scenarios,Confidence.Level=1)
LoB_tmp$Scenarios$OEP<-1 - 1/LoB_tmp$Scenarios[,"Return.Period"]

# prepare individual lob frequency parameters
freq_tmp<-list()
freq_tmp<-I.Frequency$Scenarios$fit
LoB_tmp$Freq$Distribution<-I.Frequency$Scenarios$Distribution
freq_tmp$mean<-freq_tmp$mean*(1-LoB_tmp$Miss_factor)
if (LoB_tmp$Freq$Distribution == "Negative Binomial") {
  freq_tmp$var  <- ( freq_tmp$var - (freq_tmp$var - I.Frequency$Scenarios$fit$mean)*LoB_tmp$Miss_factor )  *(1-LoB_tmp$Miss_factor)
} else {
  freq_tmp$var<-freq_tmp$var*(1-LoB_tmp$Miss_factor)
}
LoB_tmp$Freq$Freq <- writeFrequency(LoB_tmp$Freq$Distribution, freq_tmp, "Scenarios",to_write=FALSE)


title_tmp<-paste("Severity distribution fit for",LoB_tmp$LoB,"scenarios - LoB",LoB_step1,"on", length(lob_names_fit),sep=" ")
print(title_tmp)
print(paste("Severity calibration LoB:", LoB_tmp$LoB,"preliminary step completed.",sep=" "))

destroy("freq_available")
#graph scenarios
trace.scenarios(LoB_tmp$Scenarios, LoB_tmp$LoB)
{
  
  if(get.name(LoB_tmp$Freq$Freq, type="class")=="Poisson"){
    
    fits <- list();
    len_fits <- 0L;
    
    #fit if a lognormal
    fit <- try(fit.scenariosOEP.FPoisson.LogNormal(LoB_tmp$Scenarios, LoB_tmp$Threshold, LoB_tmp$Freq$Freq), TRUE)
    if(class(fit) != "try-error")
    {
      fits[[len_fits + 1L]] <- list(Freq = LoB_tmp$Freq$Freq,
                                    Sev = new("lnorm", LoB_tmp$Threshold, fit[1], fit[2]),
                                    Display = paste(len_fits+1L, ") Poisson - Lognormale", sep = ""),
                                    Error = round(100*fit[3], digits = 0)/100,
                                    Share_losses_above_PML = 1-get.cdf(new("lnorm", LoB_tmp$Threshold, fit[1], fit[2]))(LoB_tmp$PML) )
      len_fits <- len_fits+1L
    }else{
      
      fits[[len_fits + 1L]] <- list(Freq = "Error",
                                    Sev = "Error",
                                    Display = paste(len_fits+1L, ") Poisson - Lognormale", sep = ""),
                                    Error  = "Error",
                                    Share_losses_above_PML  = "Error")
      len_fits <- len_fits+1L
      
    }			
    
    
    #fit if a Weibull
    fit <- try(fit.scenariosOEP.FPoisson.Weibull(LoB_tmp$Scenarios, LoB_tmp$Threshold, LoB_tmp$Freq$Freq), TRUE)
    if(class(fit) != "try-error")
    {
      fits[[len_fits + 1L]] <- list(Freq = LoB_tmp$Freq$Freq,
                                    Sev = new("Weibull", LoB_tmp$Threshold, fit[1], fit[2]),
                                    Display = paste(len_fits+1L, ") Poisson - Weibull", sep = ""),
                                    Error = round(100*fit[3], digits = 0)/100,
                                    Share_losses_above_PML = 1-get.cdf(new("Weibull", LoB_tmp$Threshold, fit[1], fit[2]))(LoB_tmp$PML) )
      len_fits <- len_fits+1L
    }else{
      
      fits[[len_fits + 1L]] <- list(Freq = "Error",
                                    Sev = "Error",
                                    Display = paste(len_fits+1L, ") Poisson - Weibull", sep = ""),
                                    Error  = "Error",
                                    Share_losses_above_PML  = "Error")
      len_fits <- len_fits+1L
      
    }	
    
    
    #fit if a Generalized Pareto
    fit <- try(fit.scenariosOEP.FPoisson.GPareto(LoB_tmp$Scenarios, LoB_tmp$Threshold, LoB_tmp$Freq$Freq), TRUE)
    if(class(fit) != "try-error")
    {
      fits[[len_fits + 1L]] <- list(Freq = LoB_tmp$Freq$Freq,
                                    Sev = new("GPareto", LoB_tmp$Threshold, fit[1], fit[2]),
                                    Display = paste(len_fits+1L, ") Poisson - Generalized Pareto", sep = ""),
                                    Error = round(100*fit[3], digits = 0)/100,
                                    Share_losses_above_PML = 1-get.cdf(new("GPareto", LoB_tmp$Threshold, fit[1], fit[2]))(LoB_tmp$PML) )
      len_fits <- len_fits+1L
    }else{
      
      fits[[len_fits + 1L]] <- list(Freq = "Error",
                                    Sev = "Error",
                                    Display = paste(len_fits+1L, ") Poisson - Generalized Pareto", sep = ""),
                                    Error  = "Error",
                                    Share_losses_above_PML  = "Error")
      len_fits <- len_fits+1L
      
    }
    
    #fit if a Truncated Pareto
    fit <- try(fit.scenariosOEP.FPoisson.ParetoRT(LoB_tmp$Scenarios, LoB_tmp$Threshold, LoB_tmp$PML, LoB_tmp$Freq$Freq), TRUE)
    if(class(fit) != "try-error")
    {
      fits[[len_fits + 1L]] <- list(Freq = LoB_tmp$Freq$Freq,
                                    Sev = new("RTPareto", LoB_tmp$Threshold, LoB_tmp$PML, exp(fit[1])),
                                    Display = paste(len_fits+1L, ") Poisson - Pareto Right Truncated", sep = ""),
                                    Error = round(100*fit[2], digits = 0)/100,
                                    Share_losses_above_PML = 1-get.cdf(new("RTPareto", LoB_tmp$Threshold, LoB_tmp$PML, exp(fit[1])))(LoB_tmp$PML) )
      len_fits <- len_fits+1L
    }else{
      
      fits[[len_fits + 1L]] <- list(Freq = "Error",
                                    Sev = "Error",
                                    Display = paste(len_fits+1L, ") Poisson - Pareto Right Truncated", sep = ""),
                                    Error  = "Error",
                                    Share_losses_above_PML  = "Error")
      len_fits <- len_fits+1L
      
    }	
    
    
    
    
    
    #fit Custom
    #				fit <- fit.scenariosOEP.FPoisson.Custom(LoB_tmp$Scenarios, LoB_tmp$Threshold, LoB_tmp$Freq$Freq)		
    #				fits[[len_fits + 1L]] <- list(Freq = LoB_tmp$Freq$Freq,
    #												Sev = new("Custom", fit),
    #												Display = paste(len_fits+1L, ") Poisson - Custom", sep = ""),
    #												Error = 0)
    #				len_fits <- len_fits+1L
    
    tmp_error <- cbind("model" = fits[[1L]]$Display, "fitting error" =fits[[1L]]$Error, "Share of losses above PML" = fits[[1L]]$Share_losses_above_PML)
    i <- 2L
    while(i <= len_fits)
    {
      tmp_error <- rbind(tmp_error, c(fits[[i]]$Display, fits[[i]]$Error,fits[[i]]$Share_losses_above_PML))
      i <- i + 1L
    }
    tmp_error <- tmp_error[order(as.numeric(tmp_error[,2])), ]
    
    # For AoC : new folders for outputs
    write.csv(as.data.frame(tmp_error), file =paste(global_output,paste0("/Outputs/2.Severity/Supp_",id_run,"/fitting_errors_"),LoB_tmp$LoB,".csv",sep=""), row.names=FALSE)
    write.csv(as.data.frame(tmp_error), file =paste0(global_output,paste0("/Outputs/2.Severity/Supp_",id_run,"/fitting_errors.csv")), row.names=FALSE)
    
    
    LoB_tmp$FitError<-tmp_error
    
    trace.fitted.models(LoB_tmp$Scenarios, fits, len_fits, 2000,LoB_tmp$LoB)
    
    
  }else if(get.name(LoB_tmp$Freq$Freq)=="NegBin"){
    
    
    fits <- list();
    len_fits <- 0L;
    
    #fit if a lognormal
    fit <- try(fit.scenariosOEP.BinNeg.LogNormal(LoB_tmp$Scenarios, LoB_tmp$Threshold, LoB_tmp$Freq$Freq), TRUE)
    if(class(fit) != "try-error")
    {
      fits[[len_fits + 1L]] <- list(Freq = LoB_tmp$Freq$Freq,
                                    Sev = new("lnorm", LoB_tmp$Threshold, fit[1], fit[2]),
                                    Display = paste(len_fits+1L, ") NB - Lognormale", sep = ""),
                                    Error = round(100*fit[3], digits = 0)/100,
                                    Share_losses_above_PML = 1-get.cdf(new("lnorm", LoB_tmp$Threshold, fit[1], fit[2]))(LoB_tmp$PML) )
      len_fits <- len_fits+1L
      
    }else{
      
      fits[[len_fits + 1L]] <- list(Freq = "Error",
                                    Sev = "Error",
                                    Display = paste(len_fits+1L, ") NB - Lognormale", sep = ""),
                                    Error  = "Error",
                                    Share_losses_above_PML  = "Error")
      len_fits <- len_fits+1L
      
    }
    
    
    
    
    #fit if a Weibull
    fit <- try(fit.scenariosOEP.BinNeg.Weibull(LoB_tmp$Scenarios, LoB_tmp$Threshold, LoB_tmp$Freq$Freq), TRUE)
    if(class(fit) != "try-error")
    {
      fits[[len_fits + 1L]] <- list(Freq = LoB_tmp$Freq$Freq,
                                    Sev = new("Weibull", LoB_tmp$Threshold, fit[1], fit[2]),
                                    Display = paste(len_fits+1L, ") NB - Weibull", sep = ""),
                                    Error = round(100*fit[3], digits = 0)/100,
                                    Share_losses_above_PML = 1-get.cdf(new("Weibull", LoB_tmp$Threshold, fit[1], fit[2]))(LoB_tmp$PML) )
      len_fits <- len_fits+1L
    }else{
      
      fits[[len_fits + 1L]] <- list(Freq = "Error",
                                    Sev = "Error",
                                    Display = paste(len_fits+1L, ") NB - Weibull", sep = ""),
                                    Error  = "Error",
                                    Share_losses_above_PML  = "Error")
      len_fits <- len_fits+1L
      
    }
    
    
    fit <- try(fit.scenariosOEP.BinNeg.GPareto(LoB_tmp$Scenarios, LoB_tmp$Threshold, LoB_tmp$Freq$Freq), TRUE)
    if(class(fit) != "try-error")
    {
      fits[[len_fits + 1L]] <- list(Freq = LoB_tmp$Freq$Freq,
                                    Sev = new("GPareto", LoB_tmp$Threshold, fit[1], fit[2]),
                                    Display = paste(len_fits+1L, ") NB - Generalized Pareto", sep = ""),
                                    Error = round(100*fit[3], digits = 0)/100,
                                    Share_losses_above_PML = 1-get.cdf(new("GPareto", LoB_tmp$Threshold, fit[1], fit[2]))(LoB_tmp$PML) )
      len_fits <- len_fits+1L
    }else{
      
      fits[[len_fits + 1L]] <- list(Freq = "Error",
                                    Sev = "Error",
                                    Display = paste(len_fits+1L, ") NB - Generalized Pareto", sep = ""),
                                    Error  = "Error",
                                    Share_losses_above_PML  = "Error")
      len_fits <- len_fits+1L
      
    }		
    
    
    #fit if a Truncated Pareto
    fit <- try(fit.scenariosOEP.BinNeg.ParetoRT(LoB_tmp$Scenarios, LoB_tmp$Threshold, LoB_tmp$PML, LoB_tmp$Freq$Freq), TRUE)
    if(class(fit) != "try-error")
    {
      fits[[len_fits + 1L]] <- list(Freq = LoB_tmp$Freq$Freq,
                                    Sev = new("RTPareto", LoB_tmp$Threshold, LoB_tmp$PML, exp(fit[1])),
                                    Display = paste(len_fits+1L, ") NB - Pareto Right Truncated", sep = ""),
                                    Error = round(100*fit[2], digits = 0)/100,
                                    Share_losses_above_PML = 1-get.cdf(new("RTPareto", LoB_tmp$Threshold, LoB_tmp$PML, exp(fit[1])))(LoB_tmp$PML) )
      len_fits <- len_fits+1L
    }else{
      
      fits[[len_fits + 1L]] <- list(Freq = "Error",
                                    Sev = "Error",
                                    Display = paste(len_fits+1L, ") NB - Pareto Right Truncated", sep = ""),
                                    Error  = "Error",
                                    Share_losses_above_PML  = "Error")
      len_fits <- len_fits+1L
      
    }
    
    
    
    #fit if a Generalized Pareto
    
    #fit Custom
    #				fit <- fit.scenariosOEP.BinNeg.Custom(LoB_tmp$Scenarios, LoB_tmp$Threshold, LoB_tmp$Freq$Freq)
    #				fits[[len_fits + 1L]] <- list(Freq = LoB_tmp$Freq$Freq,
    #												Sev = new("Custom", fit),
    #											Display = paste(len_fits+1L, ") NB - Custom", sep = ""),
    #												Error = 0)
    #				len_fits <- len_fits+1L
    
    tmp_error <- cbind("model" = fits[[1L]]$Display, "fitting error" =fits[[1L]]$Error, "Share of losses above PML" = fits[[1L]]$Share_losses_above_PML)
    i <- 2L
    while(i <= len_fits)
    {
      tmp_error <- rbind(tmp_error, c(fits[[i]]$Display, fits[[i]]$Error,fits[[i]]$Share_losses_above_PML))
      i <- i + 1L
    }
    tmp_error <- tmp_error[order(as.numeric(tmp_error[,2])), ]
    
    # For AoC : new folders for outputs
    write.csv(as.data.frame(tmp_error), file =paste(global_output,paste0("/Outputs/2.Severity/Supp_",id_run,"/fitting_errors_"),LoB_tmp$LoB,".csv",sep=""), row.names=FALSE)
    write.csv(as.data.frame(tmp_error), file =paste0(global_output,paste0("/Outputs/2.Severity/Supp_",id_run,"/fitting_errors.csv")), row.names=FALSE)
    
    LoB_tmp$FitError<-tmp_error
    
    trace.fitted.models(LoB_tmp$Scenarios, fits, len_fits, 2000,LoB_tmp$LoB)
    
  }
}

# For AoC : new folders for outputs
write.csv(tmp_error[,1], file =paste(global_output,paste0("/Outputs/2.Severity/Supp_",id_run,"/option_choices_"),LoB_tmp$LoB,".csv",sep=""), row.names=FALSE)
write.csv(tmp_error[,1], file =paste0(global_output,paste0("/Outputs/2.Severity/Supp_",id_run,"/option_choices.csv")), row.names=FALSE)


if ( I.Frequency$Scenarios$Distribution == "Negative Binomial" ) {
  lob_freq_info <- rbind( 
    cbind( "Basis or LoB" = "Basis" , "Frequency distrib" = I.Frequency$Scenarios$Distribution, "Frequency mean" =I.Frequency$Scenarios$fit$mean,  "Frequency var" =I.Frequency$Scenarios$fit$var, "r" = fit.MME.nbinom( I.Frequency$Scenarios$fit$mean, I.Frequency$Scenarios$fit$var)[[1]], "p" = fit.MME.nbinom( I.Frequency$Scenarios$fit$mean, I.Frequency$Scenarios$fit$var)[[2]]),
    cbind("LoB" ,   LoB_tmp$Freq$Distribution,  freq_tmp$mean,  freq_tmp$var,  fit.MME.nbinom( freq_tmp$mean, freq_tmp$var)[[1]],fit.MME.nbinom( freq_tmp$mean, freq_tmp$var)[[2]])
  )
} else {
  lob_freq_info <- rbind( 
    cbind( "Basis or LoB" = "Basis" , "Frequency distrib" = I.Frequency$Scenarios$Distribution, "Frequency mean" =I.Frequency$Scenarios$fit$mean    ),
    cbind("LoB" ,   LoB_tmp$Freq$Distribution,  freq_tmp$mean )
  )
}

#################### For AoC : new folders for outputs
write.csv(as.data.frame(lob_freq_info), file =paste0(global_output,paste0("/Outputs/2.Severity/Supp_",id_run,"/lob_freq_info_"),LoB_tmp$LoB,".csv",sep=""), row.names=FALSE)
write.csv(as.data.frame(lob_freq_info), file =paste0(global_output,paste0("/Outputs/2.Severity/Supp_",id_run,"/lob_freq_info.csv")), row.names=FALSE)


destroy("fit")
print(paste("Severity calibration LoB:", LoB_tmp$LoB,"intermediary step completed.",sep=" "))



