
#____________________________________fit.MME.nbinom____________________________________
# Description:	Computes the MME estimator of the Negative Binomial distribution with the mean and the variance
# Arguments:	mu:			numeric, the mean of the distribution
#						s2:			numeric, the variance of the distribution
# Value:			a vector of two elements. The first one is the parameter r and the second one is the parameter p.
#_____________________________________________________________________________________

fit.MME.nbinom <- function(mu,s2)
{
  p <- mu/s2;
  r <- mu*p/(1-p);
  return(c(r = r, p = p));
}

#____________________________________writeFrequency____________________________________
# Description:	Writes  the frequency (csv Output) and creates the corresponding object for each method.
# Arguments:	distribution:		character, the name of the distriubtion ("Poisson" or "Negative Binomial")
#						fitList:				a list with the mean and the var of the distribution
# Value:			DistributionS4 object, an object which represents the distribution chosen.
#_____________________________________________________________________________________

distribution=I.Frequency$Scenarios$Distribution 
fitList=I.Frequency$Scenarios$fit
methodName="Scenarios"

writeFrequency <- function(distribution, fitList, methodName, to_write=TRUE)
{
  if (distribution == "Poisson")
  {
    if(fitList$mean>0)
    {
      print(paste("Chosen distribution for ", methodName, ":", distribution, " with lambda=", fitList$mean, sep = ""))
    }
    else
    {
      print(paste("Fatal Error: the inputed mean in the ", methodName, " method is not strictly positive", sep = ""))
    }
    Freq <- new("Poisson", fitList$mean);
  }
  else if(distribution == "Negative Binomial")
  {
    if(fitList$mean <  fitList$var)
    {
      param <- fit.MME.nbinom(fitList$mean, fitList$var);
      print(paste("Chosen distribution for ", methodName, ":", distribution, " with r=", param["r"], " and p=", param["p"], sep = ""))
    }
    else
    {
      print(paste("Fatal Error: the inputed variance in the ", methodName, " method is not greater than the mean", sep = ""))
    }
    Freq <- new("NegBin", param["r"], param["p"])
  }
  else
  {
    
  }
  if(to_write){
    # For AoC : new folders for outputs
    write.distr(Freq, file = paste(global_output,paste0("/Outputs/1.Frequency/Supp_",id_run, "/Frequency.csv"), sep = ""), type="liability", sep=",", dec=".");
  }
  return(Freq);
}
