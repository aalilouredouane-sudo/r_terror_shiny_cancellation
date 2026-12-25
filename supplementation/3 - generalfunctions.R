#___________________________________General Functions___________________________________
#1) loading packages
#2) declare functions
#_____________________________________________________________________________________

#1) loading packages
#library(DistributionS4)
#library(matrixcalc)
#library(dplyr)
#library(data.table)
#library(gplots)


#2) declare functions
#_____________________________________GF_dirOutput_____________________________________
# Description:	creates the tree of the directories for the outputs
# Arguments:	maidir:		character, where the tree of folder will be created?
#				dir:		each folder (all, even the one which are not the deepest).
#							example: c("Atypical", "Atypical/1.DataTreatment")
# Value:		Nothing (if maindir is wrong, the function fails and the program stops with an error)
#_____________________________________________________________________________________
GF_dirOutput <- function(main_folder, dir)
{
  a <- getwd();
  b <- try(setwd(main_folder), TRUE);
  if(class(b) == "try-error")
  {
    print("Volontary crash, main floder is not accessible or does not exist.");
  }	
  else
  {
    sdir <- sort(dir);
    for(i in 1L:length(sdir))
      dir.create(sdir[i]);
  }
  #setwd(a);
}

#_____________________________________destroy_____________________________________
# Description:	test if variable exists, if yest it destroyed if and perform a garbage colector
# Arguments:	variable:		character, name of the variable
# Value:		Nothing
#_____________________________________________________________________________________
destroy <- function(variables)
{
  for(i in 1L:length(variables))
    if(exists(variables[i]))
      rm(list = variables[i], inherits= TRUE);
  gc();
  return();#In order to return nothing, else, it is the output from gc
}


#_____________________________________OEP_builder_____________________________________
# Description:	for a given Frequency, severity returns the OEP of a Return Period
#_____________________________________________________________________________________
OEP_builder <- function(freq, sev, return_period)
{
  if(get.name(freq, type="class") == "Poisson")
  {
    return(get.quantile(sev)(1+1/get.parameter(freq)["lambda"]*log(1-1/return_period)))
  }
  else if(get.name(freq, type="class") == "NegBin")
  {
    return(get.quantile(sev)(1/(1-get.parameter(freq)["p"])*(1 - get.parameter(freq)["p"]/((1-1/return_period)^(1/get.parameter(freq)["r"])))))
  }
}

#_____________________________________________Summary_of_Input_parameters.addNew__________________
# Description:	Summarize in  a data frame all the input parameters
#________________________________________________________________________________________________


Summary_of_Input_parameters.addNew <- function(Summary_of_Input_parameters, parameter, value){
  
  result = Summary_of_Input_parameters
  for (i in 1:length(parameter)){
    size = length(result$PARAMETER)
    result$PARAMETER[size+1] = parameter[i]
    result$VALUE[size+1] = value[i]
  }
  return(result)
}


I.Main <- list() 

I.Main$Target.year<-"YY"
I.Main$Entity.name<-entity_name
I.Main$SubEntity<-entity_name
I.Main$MM_name<-peril_type
I.Main$Currency<-local_currency
I.Main$Zone<-entity_name
I.Main <<- I.Main
# Output lists
I.Frequency <<- list(Scenarios = list())
O.Frequency <<- list(Scenarios = list())

I.Severity <<- list(Scenarios = list())
O.Severity <<- list(Scenarios = list())

# For AoC : Folder rewording for AoC steps
GF_dirOutput(main_folder=global_output, dir=c("Inputs","Inputs/Supp",paste0("Inputs/Supp/Supp_",id_run),
                                              "Outputs",
                                              "Outputs/1.Frequency", paste0("Outputs/1.Frequency/Supp_",id_run),
                                              "Outputs/2.Severity", paste0("Outputs/2.Severity/Supp_",id_run),
                                              "Outputs/3.Reporting", paste0("Outputs/3.Reporting/Supp_",id_run)))

