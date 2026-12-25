#__________________________________Inputing Frequency__________________________________
#0) 	BN OEP COMPUTE
#1) 	LOGNORMAL - NEGATIVE BINOMIAL
#2)   WEIBULL - NEGATIVE BINOMIAL
#3)   PARETO RIGHT TRUNCATED - NEGATIVE BINOMIAL
#4)   GENERALIZED PARETO - NEGATIVE BINOMIAL
#5)   CUSTOM - NEGATIVE BINOMIAL
#______________________________________________________________________________________

# ---------------------------------------------------------------------------------------------
#0)   BN OEP COMPUTE
# ---------------------------------------------------------------------------------------------

#_____________________________BN.OEP.Compute__________________________________
# Description:	
# Arguments:	
# Value:			
#_____________________________________________________________________________________

BN.OEP.Compute <- function(point, severity, freq)
{
  Etendue=0:200
  F=get.cdf(severity)(point)
  
  FREQ=dnbinom(Etendue,get.parameter(freq, type="class")["r"],get.parameter(freq, type="class")["p"])
  SEV=F^Etendue
  return(sum(FREQ*SEV))
}


# ---------------------------------------------------------------------------------------------
#1)   LOGNORMAL - NEGATIVE BINOMIAL
# ---------------------------------------------------------------------------------------------

#________________________fit.scenariosOEP.BinNeg.LogNormal_______________________________
# Description:	This functions fit a LogNormal severity for a given OEP, Frequency
# Arguments:	tab_OEP: 	the OEP with column 1 being the Return Period, column2 the amount, column3 1-OEP(x)
#						threshold: 	the threshold value
#						freq:	 		the frequency distribution
# Value:			returns mu, sigma and the error
#_____________________________________________________________________________________

fit.scenariosOEP.BinNeg.LogNormal <- function(tab_OEP, threshold, freq)
{
  
  Fx <- (1-get.parameter(freq)[2]/(1-1/tab_OEP$Return.Period)^(1/get.parameter(freq)[1]))/(1-get.parameter(freq)[2])
  
  #If an exact solution may exist
  if(ifelse(sum(is.nan(Fx)|is.infinite(Fx))>0,FALSE,sum(Fx<0)==0))
  {
    error_function <- function(p)
    {
      if (p[2L] >0)
      {
        OEP_NB_LN <- 1-(get.parameter(freq)[2]/(1-plnorm(tab_OEP$Amount-threshold,meanlog=p[1L],sdlog=p[2L])*(1-get.parameter(freq)[2])))^get.parameter(freq)[1]
        resid <- tab_OEP[, "Confidence.Level"]*((1/OEP_NB_LN - 1/(1-tab_OEP[, "OEP"]))^2)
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
    fn_ln_poi <- function(param)
    {
      if (param[2L] >1e-8)
      {
        tfunction <- new("lnorm", threshold, param[1L], param[2L])
        resid <- array(0, dim=nrow(tab_OEP))
        tmp <- numeric(nrow(tab_OEP))
        for(i in 1L:nrow(tab_OEP))
          tmp[i] <-BN.OEP.Compute(tab_OEP[i,"Amount"] , tfunction, freq)
        
        resid <- tab_OEP[, "Confidence.Level"]*((1/(1-tmp) - 1/(1-tab_OEP[, "OEP"]))^2)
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
    
    #defining starting point
    # solution positive de l'équation du 2ème degré de l'espérance de X permettant, en supposant que mu=sigma, d'avoir un ordre de grandeur du mu de départ
    tmp <- -1+ sqrt(1 + 2*log((mean(tab_OEP[,"Amount"])-threshold)/get.mean(freq)))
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


# ---------------------------------------------------------------------------------------------
#2)   WEIBULL - NEGATIVE BINOMIAL
# ---------------------------------------------------------------------------------------------

#________________________fit.scenariosOEP.BinNeg.Weibull_______________________________
# Description:	This functions fit a Weibull severity for a given OEP and a given Frequency
# Arguments:	tab_OEP: 	the OEP with column 1 being the Return Period, column2 the amount, column3 1-OEP(x)
#						threshold: 	the threshold value
#						freq:	 		the frequency distribution
# Value:			returns shape, scale and the error
#_____________________________________________________________________________________
fit.scenariosOEP.BinNeg.Weibull <- function(tab_OEP, threshold, freq)
{
  
  Fx <- (1-get.parameter(freq)[2]/(1-1/tab_OEP$Return.Period)^(1/get.parameter(freq)[1]))/(1-get.parameter(freq)[2])
  
  #If an exact solution may exist
  if(ifelse(sum(is.nan(Fx)|is.infinite(Fx))>0,FALSE,sum(Fx<0)==0))
  {
    error_function <- function(p)
    {
      if((p[1]>0)&(p[2]>0))
      {
        OEP_NB_WEI <- 1-(get.parameter(freq)[2]/(1-pweibull(tab_OEP$Amount-threshold,shape=p[1L],scale=p[2L])*(1-get.parameter(freq)[2])))^get.parameter(freq)[1]
        resid <- tab_OEP[, "Confidence.Level"]*((1/OEP_NB_WEI - 1/(1-tab_OEP[, "OEP"]))^2)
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
      if((p[1] > 1e-08) && (p[1] < 1e3))
      {
        tfunction <- new("Weibull", threshold, p[1L], p[2L])
        resid <- array(0, dim=nrow(tab_OEP))
        tmp <- numeric(nrow(tab_OEP))
        for(i in 1L:nrow(tab_OEP))
          tmp[i] <-BN.OEP.Compute(tab_OEP[i,"Amount"] , tfunction, freq)
        
        resid <- tab_OEP[, "Confidence.Level"]*((1/(1-tmp) - 1/(1-tab_OEP[, "OEP"]))^2)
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
        return(Inf)
      }
    }
    
    #defining starting point
    par_start <- c(1,-mean(tab_OEP[,"Amount"])/log(0.1))
    #optimizing solution
    solution <- optim(par_start, fn_wb_poi, control = list(abstol=1e-10))$par
    solution[3L] <- fn_wb_poi(solution)
  }  
  else
  {
    solution[3L] <- error_function(solution)
  }  
  
  return(solution)
}


# ---------------------------------------------------------------------------------------------
#3)   PARETO RIGHT TRUNCATED - NEGATIVE BINOMIAL
# ---------------------------------------------------------------------------------------------

#_________________________fit.scenariosOEP.BinNeg.ParetoRT_______________________________
# Description:	This functions fit a ParetoRT severity for a given OEP, PML and a frequency
# Arguments:	tab_OEP: 	the OEP with column 1 being the Return Period, column2 the amount, column3 1-OEP(x)
#						threshold: 	the threshold value
#						freq:	 		the frequency distribution
# Value:			returns shape and the error
#_____________________________________________________________________________________

fit.scenariosOEP.BinNeg.ParetoRT <- function(tab_OEP, threshold, PML,  freq){
  fn_par_poi <- function(p) 
  {
    if ((exp(p[1]) > 1e-08) && (exp(p[1]) < 100))
    {
      tfunction <- new("RTPareto", threshold, PML, exp(p[1]))
      resid <- array(0, dim=nrow(tab_OEP))
      tmp <- numeric(nrow(tab_OEP))
      for(i in 1L:nrow(tab_OEP))
        tmp[i] <-BN.OEP.Compute(tab_OEP[i,"Amount"] , tfunction, freq)
      
      resid <- tab_OEP[, "Confidence.Level"]*((1/(1-tmp) - 1/(1-tab_OEP[, "OEP"]))^2)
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
      return(Inf)
    }
  }
  
  #defining starting point
  par_start <- c(0)
  
  #optimizing solution
  solution <- optim(par_start, fn_par_poi, control = list(abstol=1e-10))$par
  solution[2L] <- fn_par_poi(solution)
  return(solution)
}


# ---------------------------------------------------------------------------------------------
#4)   GENERALIZED PARETO - NEGATIVE BINOMIAL
# ---------------------------------------------------------------------------------------------


#_________________________fit.scenariosOEP.BinNeg.ParetoRT_______________________________
# Description:	This functions fit a ParetoRT severity for a given OEP, PML and a frequency
# Arguments:	tab_OEP: 	the OEP with column 1 being the Return Period, column2 the amount, column3 1-OEP(x)
#						threshold: 	the threshold value
#						freq:	 		the frequency distribution
# Value:			returns shape, scale and the error
#_____________________________________________________________________________________

fit.scenariosOEP.BinNeg.GPareto <- function(tab_OEP, threshold, freq)
{
  tmp_r <- get.parameter(freq)[1]
  tmp_p <- get.parameter(freq)[2]
  sev_p <- (1-tmp_p*(1-1/tab_OEP$Return.Period)^(-1/tmp_r))/(1-tmp_p)
  
  #If an exact solution may exist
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
        
        OEP_NB_GPD <- 1-(get.parameter(freq)[2]/(1-FGPD(tab_OEP$Amount,param_xi=p[1L],param_sigma=p[2L])*(1-get.parameter(freq)[2])))^get.parameter(freq)[1]
        
        resid <- tab_OEP[, "Confidence.Level"]*((1/OEP_NB_GPD - 1/(1-tab_OEP[, "OEP"]))^2)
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
      if(exp(p[1]) > 1e-08 && exp(p[1]) <100)
      {
        tfunction <- new("GPareto", threshold, exp(p[1]), p[2])
        resid <- array(0, dim=nrow(tab_OEP))
        tmp <- numeric(nrow(tab_OEP))
        for(i in 1L:nrow(tab_OEP))
          tmp[i] <-BN.OEP.Compute(tab_OEP[i,"Amount"] , tfunction, freq)
        
        resid <- tab_OEP[, "Confidence.Level"]*((1/(1-tmp) - 1/(1-tab_OEP[, "OEP"]))^2)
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
    
    #defining starting point
    par_start <- c(-0.5, tab_OEP[,"Amount"]/10)
    
    #optimizing solution
    solution <- optim(par_start, fn_par_poi, control = list(abstol=1e-10))$par
    solution[3L] <- fn_par_poi(solution)
    solution[1L] <- exp(solution[1L])
  }
  else
  {
    solution[3L] <- error_function(solution)  
  }
  
  return(solution)
}




# ---------------------------------------------------------------------------------------------
#5)   CUSTOM - NEGATIVE BINOMIAL
# ---------------------------------------------------------------------------------------------


#_________________________fit.scenariosOEP.BinNeg.ParetoRT_______________________________
# Description:	This returns the quantiles of a custom distribution fitting the OEP
# Arguments:	tab_OEP: 	the OEP with column 1 being the Return Period, column2 the amount, column3 1-OEP(x)
#						threshold: 	the threshold value
#						freq:	 		the frequency distribution
# Value:			returns shape, scale and the error
#_____________________________________________________________________________________

fit.scenariosOEP.BinNeg.Custom <- function(tab_OEP, threshold, freq)
{	
  tab_OEP <- tab_OEP[tab_OEP[, "Return.Period"]>1,]
  
  p <- get.parameter(freq, type="class")["p"]
  r <- get.parameter(freq, type="class")["r"]
  
  probs <- 1/(1-p)*(1-p/((1-1/tab_OEP[, "Return.Period"])^(1/r)))
  I <- probs>0
  probs <- probs[I]
  tab_OEP <- tab_OEP[I,]
  custom <- cbind(probs = probs, Amount = tab_OEP[, "Amount"])
  
  #imposing a 0 quantile equal to threshold
  if(custom[1L, "probs"] != 0)
    custom <- rbind(c(0, threshold), custom)
  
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

