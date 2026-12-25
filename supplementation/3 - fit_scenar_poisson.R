#__________________________________Inputing Frequency__________________________________
#1) LOGNORMAL - POISSON
#2)   WEIBULL - POISSON
#3)   PARETO RIGHT TRUNCATED - POISSON
#4)   GENERALIZED PARETO - POISSON
#5)   CUSTOM - POISSON
#______________________________________________________________________________________

# ---------------------------------------------------------------------------------------------
#1)   LOGNORMAL - POISSON
# ---------------------------------------------------------------------------------------------

#________________________fit.scenariosOEP.FPoisson.LogNormal_______________________________
# Description:	This functions fit a LogNormal severity for a given OEP, Frequency
# Arguments:	tab_OEP: 	the OEP with column 1 being the Return Period, column2 the amount, column3 1-OEP(x)
#						threshold: 	the threshold value
#						freq:	 		the frequency distribution
# Value:			returns mu, sigma and the error
#_____________________________________________________________________________________

fit.scenariosOEP.FPoisson.LogNormal <- function(tab_OEP, threshold, freq)
{ 
  
  Fx <- 1+log(1-1/tab_OEP$Return.Period)/get.parameter(freq)
  #If an exact solution may exist 
  if(ifelse(sum(is.nan(Fx)|is.infinite(Fx))>0,FALSE,sum(Fx<0)==0))
  {
    #Error function
    error_function <- function(p) 
    { 
      if(p[2L] > 0)
      {
        OEP_POI_LN <- 1-exp(-get.mean(freq)*(1 - plnorm(tab_OEP[,"Amount"] - threshold,meanlog =p[1L],sdlog=p[2L])))
        resid <- tab_OEP[,"Confidence.Level"]*(1/OEP_POI_LN - 1/(1-tab_OEP[,"OEP"]))^2
        resid[tab_OEP[, "OEP"] < 0.5 & is.nan(resid)] <- 0
        if(any(is.nan(resid)))
        {
          return(Inf)
        }
        else
        {
          return(sum(resid))
        }
      }
      else
      {
        return(Inf)
      }
    }
    
    #Calibration with closed form formulas
    param_sigma <- (log(tab_OEP$Amount[1]-threshold)-log(tab_OEP$Amount[2]-threshold))/(qnorm(Fx[1],mean = 0,sd=1)-qnorm(Fx[2],mean=0,sd=1))
    param_mu <- log(tab_OEP$Amount[1]-threshold)-param_sigma*qnorm(Fx[1],mean=0,sd=1)
    #Solution
    solution <- c(param_mu,param_sigma)
  }
  else
  {
    solution <- c(NA,NA)
  }  
  
  #If exact solution does not exist, optimisation algorithm to reduce error function 
  if((sum(is.na(solution))+sum(is.infinite(solution))+ifelse(is.na(solution[2]),0,solution[2]<0))>0)
  {
    fn_ln_poi <- function(p) 
    {
      if(p[2L] > 0)
      {
        resid <- array(0, dim=nrow(tab_OEP))
        resid <- tab_OEP[,"Confidence.Level"]*(1/(1-exp(-get.mean(freq)*(1 - plnorm(tab_OEP[,"Amount"] - threshold, p[1L], p[2L])))) - 1/(1-tab_OEP[,"OEP"]))^2
        resid[tab_OEP[, "OEP"] < 0.5 & is.nan(resid)] <- 0
        if(any(is.nan(resid)))
        {
          return(Inf)
        }
        else
        {
          return(sum(resid))
        }
      }
      else
      {
        return(Inf)
      }
    }
    
    #defining starting point
    # solution positive de l'équation du 2ème degré permettant, en supposant que mu=sigma, d'avoir un ordre de grandeur du mu de départ
    tmp <- -1+ (1 + 2*log((mean(tab_OEP[,"Amount"])-threshold)/get.mean(freq)))^(1/2)
    par_start <- c(tmp,tmp)
    
    #optimizing solution
    solution <- optim(par_start, fn_ln_poi, control = list(abstol=1e-10))$par
    
    solution[3L] <- fn_ln_poi(solution)
  }  
  else
  {
    solution[3L] <- error_function(solution)
  }  
  
  return(solution)
}


#_________________________fit.scenariosOEP.LPoisson.LogNormal ______________________________
# Description:	This functions fit a LogNormal severity for a given OEP
# Arguments:	tab_OEP: 	the OEP with column 1 being the Return Period, column2 the amount, column3 1-OEP(x)
#						threshold: 	the threshold value
# Value:			returns lambda, mu, sigma and the error
#_____________________________________________________________________________________

fit.scenariosOEP.LPoisson.LogNormal <- function(tab_OEP, threshold)
{
  fn_ln_poi <- function(p)
  {
    if((p[1L] < 6) && (p[2L] > 0))
    {
      resid <- array(0, dim=nrow(tab_OEP))
      resid <- tab_OEP[,"Confidence.Level"]*(1/(1-exp(-exp(p[1L])*(1 - plnorm(tab_OEP[,"Amount"] - threshold, p[2L], p[3L])))) - 1/(1-tab_OEP[,"OEP"]))^2
      resid[tab_OEP[, "OEP"] < 0.5 & is.nan(resid)] <- 0
      
      if(any(is.nan(resid)))
      {
        return(Inf)
      }
      else
      {
        return(sum(resid))
      }
    }
    else
    {
      return(Inf)
    }
  }
  
  #defining starting point
  # solution positive de l'équation du 2ème degré permettant, en supposant que mu=sigma, d'avoir un ordre de grandeur du mu de départ
  tmp <- -1+ (1 + 2*log((mean(tab_OEP[,"Amount"])-threshold)/1))^(1/2)
  par_start <- c(0,tmp,tmp)
  
  #optimizing solution
  solution <- optim(par_start, fn_ln_poi, control = list(abstol=1e-10))$par
  solution[4L] <- fn_ln_poi(solution)
  return(solution)
}



# ---------------------------------------------------------------------------------------------
#2)   WEIBULL - POISSON
# ---------------------------------------------------------------------------------------------

#________________________fit.scenariosOEP.FPoisson.Weibull_______________________________
# Description:	This functions fit a Weibull severity for a given OEP and a given Frequency
# Arguments:	tab_OEP: 	the OEP with column 1 being the Return Period, column2 the amount, column3 1-OEP(x)
#						threshold: 	the threshold value
#						freq:	 		the frequency distribution
# Value:			returns shape, scale and the error
#_____________________________________________________________________________________
#Poisson Weibull
fit.scenariosOEP.FPoisson.Weibull <- function(tab_OEP, threshold, freq)
{ 
  
  Fx <- 1+log(1-1/tab_OEP$Return.Period)/get.parameter(freq)
  #If an exact solution may exist
  if(ifelse(sum(is.nan(Fx)|is.infinite(Fx))>0,FALSE,sum(Fx<0)==0))
  {
    #Error function
    error_function <- function(p)
    {
      if((p[1]>0)&(p[2]>0))
      {
        OEP_POI_WEI <- 1-exp(-get.mean(freq)*(1 - pweibull(tab_OEP[,"Amount"] - threshold, shape=p[1L], scale=p[2L])))
        resid <- tab_OEP[,"Confidence.Level"]*(1/OEP_POI_WEI - 1/(1-tab_OEP[,"OEP"]))^2
        resid[tab_OEP[, "OEP"] < 0.5 & is.nan(resid)] <- 0
        
        if(any(is.nan(resid)))
        {
          return(Inf)
        }
        else
        {
          return(sum(resid))
        }
        
      }
      else
      {
        return(1e10)
      }
    }
    
    #Calibration with closed form formulas
    param_a <- log(log(1-Fx[1])/log(1-Fx[2]))*1/log((tab_OEP$Amount[1]-threshold)/(tab_OEP$Amount[2]-threshold))
    param_b <- (tab_OEP$Amount[1]-threshold)/((-log(1-Fx[1]))^(1/param_a))
    
    #solution
    solution <- c(param_a,param_b) 
    
  }  
  else
  {
    solution <- c(NA,NA)
  }  
  
  #If exact solution does not exist, optimisation algorithm to reduce error function 
  if((sum(is.na(solution))+sum(is.infinite(solution))+ifelse(sum(is.na(solution))>0,0,sum(solution<0)))>0)
  {
    
    fn_wb_poi <- function(p)
    {
      resid <- array(0, dim=nrow(tab_OEP))
      resid <- tab_OEP[,"Confidence.Level"]*(1/(1-exp(-get.mean(freq)*exp(-((tab_OEP[,"Amount"] - threshold)/exp(p[1L]))^(exp(p[2L]))))) - 1/(1-tab_OEP[,"OEP"]))^2
      resid[tab_OEP[, "OEP"] < 0.5 & is.nan(resid)] <- 0
      
      if(any(is.nan(resid)))
      {
        return(Inf)
      }
      else
      {
        return(sum(resid))
      }
    }
    
    #defining starting point
    par_start <- c(log(-mean(tab_OEP[,"Amount"])/log(0.1)),0)
    #optimizing solution
    solution <- optim(par_start, fn_wb_poi, control = list(abstol=1e-10))$par
    solution[3L] <- fn_wb_poi(solution)
    solution[1:2] <- exp(solution[2:1]) 
  }
  else
  {
    solution[3L] <- error_function(solution) 
  }  
  
  return(solution)
}


#________________________fit.scenariosOEP.FPoisson.Weibull_______________________________
# Description:	This functions fit a Weibull severity for a given OEP
# Arguments:	tab_OEP: 	the OEP with column 1 being the Return Period, column2 the amount, column3 1-OEP(x)
#						threshold: 	the threshold value
# Value:			returns lambda, shape, scale and the error
#_____________________________________________________________________________________
fit.scenariosOEP.LPoisson.Weibull <- function(tab_OEP, threshold)
{
  fn_wb_poi <- function(p)
  {
    if (p[1L] < 6)
    {
      resid <- array(0, dim=nrow(tab_OEP))
      resid <- tab_OEP[,"Confidence.Level"]*(1/(1-exp(-exp(p[1L])*exp(-((tab_OEP[,"Amount"] - threshold)/exp(p[2L]))^(exp(p[3L]))))) - 1/(1-tab_OEP[,"OEP"]))^2
      resid[tab_OEP[, "OEP"] < 0.5 & is.nan(resid)] <- 0
      
      if(any(is.nan(resid)))
      {
        return(Inf)
      }
      else
      {
        return(sum(resid))
      }
    }
    else
    {
      return(Inf)
    }
  }
  #defining starting point
  par_start <- c(0,log(-mean(tab_OEP[,"Amount"])/log(0.1)),0)
  #optimizing solution
  solution <- optim(par_start, fn_wb_poi, control = list(abstol=1e-10))$par
  solution[4L] <- fn_wb_poi(solution)
  return(solution)
}

# ---------------------------------------------------------------------------------------------
#3)   PARETO RIGHT TRUNCATED - POISSON
# ---------------------------------------------------------------------------------------------

#_________________________fit.scenariosOEP.FPoisson.ParetoRT_______________________________
# Description:	This functions fit a ParetoRT severity for a given OEP, PML and a frequency
# Arguments:	tab_OEP: 	the OEP with column 1 being the Return Period, column2 the amount, column3 1-OEP(x)
#						threshold: 	the threshold value
#						freq:	 		the frequency distribution
# Value:			returns shape and the error
#_____________________________________________________________________________________

fit.scenariosOEP.FPoisson.ParetoRT <- function(tab_OEP, threshold, PML, freq)
{
  fn_par_poi <- function(p) 
  {
    resid <- array(0, dim=nrow(tab_OEP))
    resid <- tab_OEP[,"Confidence.Level"]*(1/(1-exp(-get.mean(freq)*(1-(1-(threshold/tab_OEP[,"Amount"])^exp(p[1L]))/((1-(threshold/PML)^exp(p[1L]))))))  - 1/(1-tab_OEP[,"OEP"]))^2
    resid[tab_OEP[, "OEP"] < 0.5 & is.nan(resid)] <- 0
    
    if(any(is.nan(resid)))
    {
      return(Inf)
    }
    else
    {
      return(sum(resid))
    }
  }
  
  #defining starting point
  par_start <- 0
  
  #optimizing solution
  solution <- optim(par_start, fn_par_poi, control = list(abstol=1e-10))$par
  solution[2L] <- fn_par_poi(solution)
  return(solution)
}


#_________________________fit.scenariosOEP.LPoisson.ParetoRT_______________________________
# Description:	This functions fit a ParetoRT severity for a given OEP and PML
# Arguments:	tab_OEP: 	the OEP with column 1 being the Return Period, column2 the amount, column3 1-OEP(x)
#						threshold: 	the threshold value
# Value:			returns lambda, shape and the error
#_____________________________________________________________________________________
fit.scenariosOEP.LPoisson.ParetoRT <- function(tab_OEP, threshold, PML)
{
  fn_par_poi <- function(p) 
  {
    if (p[1L] < 6)
    {
      resid <- array(0, dim=nrow(tab_OEP))
      resid <- tab_OEP[,"Confidence.Level"]*(1/(1-exp(-exp(p[1L])*(1-(1-(threshold/tab_OEP[,"Amount"])^exp(p[2L]))/((1-(threshold/PML)^exp(p[2L]))))))  - 1/(1-tab_OEP[,"OEP"]))^2
      resid[tab_OEP[, "OEP"] < 0.5 & is.nan(resid)] <- 0
      
      if(any(is.nan(resid)))
      {
        return(Inf)
      }
      else
      {
        return(sum(resid))
      }
    }
    else
    {
      return(Inf)
    }
  }
  
  #defining starting point
  par_start <- c(0,1)
  
  #optimizing solution
  solution <- optim(par_start, fn_par_poi, control = list(abstol=1e-10))$par
  solution[3L] <-fn_par_poi(solution)
  return(solution)
}

# ---------------------------------------------------------------------------------------------
#4)   GENERALIZED PARETO - POISSON
# ---------------------------------------------------------------------------------------------


#_________________________fit.scenariosOEP.FPoisson.GPareto_______________________________
# Description:	This functions fit a ParetoRT severity for a given OEP, PML and a frequency
# Arguments:	tab_OEP: 	the OEP with column 1 being the Return Period, column2 the amount, column3 1-OEP(x)
#						threshold: 	the threshold value
#						freq:	 		the frequency distribution
# Value:			returns shape, scale and the error
#_____________________________________________________________________________________

fit.scenariosOEP.FPoisson.GPareto <- function(tab_OEP, threshold, freq){
  
  sev_p <- 1+log(1-1/tab_OEP$Return.Period)/get.parameter(freq)
  
  #if an exact solution may exist
  if(ifelse(sum(is.nan(sev_p)|is.infinite(sev_p))>0,FALSE,sum(sev_p<0)==0))
  {
    error_function <- function(p) 
    {
      if(p[2]>0)
      {
        
        FGPD <- function(u,param_xi,param_sigma)
        {
          return(1-(1+param_xi*(u-threshold)/param_sigma)^(-1/param_xi))  
        }
        
        OEP_POI_GPD <- c(1-exp(get.parameter(freq)*(FGPD(tab_OEP$Amount[1],p[1],p[2])-1)),1-exp(get.parameter(freq)*(FGPD(tab_OEP$Amount[2],p[1],p[2])-1)))
        resid <- tab_OEP[, "Confidence.Level"]*((1/OEP_POI_GPD - 1/(1-tab_OEP[, "OEP"]))^2)
        resid[tab_OEP[, "OEP"]< 0.5 & is.nan(resid)] <- 0
        if(any(is.nan(resid)))
        {
          return(Inf)
        }
        else
        {
          return(sum(resid))
        }
      }
      else
      {
        return(1e10)
      }
    }
    
    #Newton algorithm to find xi 
    search_xi <- function(mu,x1,p1,x2,p2){
      #initialisation
      NumIters <- 0
      OldXi <- 0.5
      ObjTarget <- log(x1 - mu) - log(x2 - mu)
      m1p1 <- 1 - p1
      lm1p1 <- log(m1p1)
      m1p2 <- 1 - p2
      lm1p2 <- log(m1p2)  
      l1 <- NULL
      l2 <- NULL
      NewXi <- NULL
      err_abs <- 2
      tmp_count <- 0
      while((tmp_count<101)&(err_abs>1.49011611938477e-08))
      {
        tmp_count <- tmp_count+1
        l1 = m1p1^-OldXi
        l2 = m1p2^-OldXi
        l1m1 = l1 - 1
        l2m1 = l2 - 1
        ObjFunc = log(abs(l1m1)) - log(abs(l2m1)) - ObjTarget
        Deriv = l2 * lm1p2/l2m1 - l1*lm1p1/l1m1
        NewXi = OldXi - ObjFunc/Deriv
        NumIters = NumIters + 1
        err_abs <- abs(NewXi-OldXi)
        OldXi <- NewXi
        
      }
      
      return(c(NewXi,NewXi*(x1 - mu)/(m1p1^-NewXi-1)))
    }
    
    solution <- NULL
    solution<- search_xi(threshold,tab_OEP$Amount[1],sev_p[1],tab_OEP$Amount[2],sev_p[2])   
    
  }
  else
  {
    solution <- c(NA,NA)
  }  
  
  
  #If an exact solution does not exist, optimisation algorithm to reduce error function 
  if((sum(is.na(solution))+sum(is.infinite(solution))+ifelse(is.na(solution[2]),0,solution[2]<0))>0)
  {
    fn_par_poi <- function(p) 
    {
      resid <- array(0, dim=nrow(tab_OEP))
      resid <- tab_OEP[,"Confidence.Level"]*(1/(1-exp(-get.mean(freq)*(1+p[1L]*(tab_OEP[,"Amount"] - threshold)/p[2L])^(-1/p[1L]))) - 1/(1-tab_OEP[,"OEP"]))^2
      resid[tab_OEP[, "OEP"] < 0.5 & is.nan(resid)] <- 0
      
      if(any(is.nan(resid)))
      {
        return(Inf)
      }
      else
      {
        return(sum(resid))
      }
    }
    
    #defining starting point
    par_start <- c(1, (mean(tab_OEP[,"Amount"])-threshold)/10)
    
    #optimizing solution
    solution <- optim(par_start, fn_par_poi, control = list(abstol=1e-10))$par
    solution[3L] <- fn_par_poi(solution)
  }
  else
  {
    solution[3L] <- error_function(solution)
  }  
  
  return(solution)
}

#_________________________fit.scenariosOEP.LPoisson.GPareto_______________________________
# Description:	This functions fit a ParetoRT severity for a given OEP, PML
# Arguments:	tab_OEP: 	the OEP with column 1 being the Return Period, column2 the amount, column3 1-OEP(x)
#						threshold: 	the threshold value
#						freq:	 		the frequency distribution
# Value:			returns lambda, shape, scale and the error
#_____________________________________________________________________________________

fit.scenariosOEP.LPoisson.GPareto <- function(tab_OEP, threshold){
  fn_par_poi <- function(p) 
  {
    if (p[1L] < 6)
    {
      resid <- array(0, dim=nrow(tab_OEP))
      resid <- tab_OEP[,"Confidence.Level"]*(1/(1-exp(-(1+p[1L]*(tab_OEP[,"Amount"] - threshold)/p[2L])^(-1/p[1L]))) - 1/(1-tab_OEP[,"OEP"]))^2
      resid[tab_OEP[, "OEP"] < 0.5 & is.nan(resid)] <- 0
      
      if(any(is.nan(resid)))
      {
        return(Inf)
      }
      else
      {
        return(sum(resid))
      }
    }
    else
    {
      return(Inf)
    }
  }
  
  #defining starting point
  par_start <- c(1, (mean(tab_OEP[,"Amount"])-threshold)/10)
  
  #optimizing solution
  solution <- optim(par_start, fn_par_poi, control = list(abstol=1e-10))$par
  solution[3L] <- fn_par_poi(solution)
  return(c(0,solution))
}



# ---------------------------------------------------------------------------------------------
#5)   CUSTOM - POISSON
# ---------------------------------------------------------------------------------------------


#_________________________fit.scenariosOEP.BinNeg.ParetoRT_______________________________
# Description:	This returns the quantiles of a custom distribution fitting the OEP
# Arguments:	tab_OEP: 	the OEP with column 1 being the Return Period, column2 the amount, column3 1-OEP(x)
#						threshold: 	the threshold value
#						freq:	 		the frequency distribution
# Value:			returns shape, scale and the error
#_____________________________________________________________________________________

fit.scenariosOEP.FPoisson.Custom <- function(tab_OEP, threshold, freq)
{
  tab_OEP <- tab_OEP[tab_OEP[, "Return.Period"]>1,]
  probs <- 1+log(1- 1/tab_OEP[, "Return.Period"])/get.parameter(freq, type="class")["lambda"]
  I <- probs>0
  probs <- probs[I]
  tab_OEP <- tab_OEP[I,]
  
  custom <- cbind(probs = probs, Amount = tab_OEP[, "Amount"])
  if(custom[1L, "probs"] != 0)
    custom <- rbind(c(0, threshold), custom)
  
  #imposing a 0 quantile equal to threshold
  if(any(custom[, "Amount"] < threshold))
  {
    custom[custom[, "Amount"] < threshold, "Amount"] <- threshold
    add(LogFile) <- "Scenarios Warning, Scenarios with amount less than the threshold have been replaced by threshold amount"
  }
  
  #linear interpolation for 1 Quantile
  n <- nrow(custom)
  if(custom[n, "probs"] != 1)
    custom <- rbind(custom, c(1, (custom[n,2L]-custom[n-1L,2L])/(custom[n,1L]-custom[n-1L,1L])*(1-custom[n,1L])+ custom[n,2L]))
  custom <- custom[custom[, 1L] >= 0, ];
  return(custom)
}
