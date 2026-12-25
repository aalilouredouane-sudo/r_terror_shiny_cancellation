
# creates individual lob main variable
LoB_tmp<-list(LoB=NA,Scenarios=NA,Threshold=NA,PML=NA,Miss_factor=NA)

# gathers individual lob input paramters
LoB_tmp$LoB<-lob_names_custom[LoB_step2]
sev_table <- I.Severity$Scenarios$Scenarios2[,c(1,match(LoB_tmp$LoB,colnames(I.Severity$Scenarios$Scenarios2)))]
LoB_tmp$Threshold<-sev_table[sev_table[,1]==0,2]
LoB_tmp$PML<-sev_table[sev_table[,1]==1,2]
LoB_tmp$Miss_factor<-   I.Main$MLScenarios$Miss_factors[match(lob_names_custom , I.Main$MLScenarios$Miss_factors[,1]), 2] [LoB_step2]

# prepare individual lob severity parameters
LoB_tmp$Scenarios <- sev_table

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


title_tmp<-paste("Severity custom distribution loaded for",LoB_tmp$LoB," - LoB",LoB_step1-1+LoB_step2,"on",length(lob_names_custom),sep=" ")
print(title_tmp)
print(paste("Severity calibration LoB:", LoB_tmp$LoB,"preliminary step completed.",sep=" "))

destroy("freq_available")
#graph scenarios
# trace.scenarios(LoB_tmp$Scenarios, LoB_tmp$LoB)

fits <- list();
len_fits <- 0;

#fit Custom
fits[[len_fits + 1L]] <- list(Freq = LoB_tmp$Freq$Freq,
                              Sev = new("Custom", as.matrix(LoB_tmp$Scenarios,byrow=TRUE)),
                              #try(set.parameter(Sev,type="liability") <- as.matrix(LoB_tmp$Scenarios) ,silent=TRUE),
                              Display = paste(len_fits+1L, ") ",LoB_tmp$Freq$Distribution," - Custom distrib", sep = ""),
                              Error = 0)
len_fits <- len_fits+1L

destroy("fit")
print(paste("Custom Severity loaded LoB:", LoB_tmp$LoB,"intermediary step completed.",sep=" "))

LoB_tmp$Distribution <- "Custom"

LoB_tmp$Sev<-fits[[1]]$Sev

# For AoC
write.distr(LoB_tmp$Sev,paste0(global_output,paste0("/Outputs/2.Severity/Supp_",id_run,"/Severity_"),LoB_tmp$LoB,".csv",sep=""),sep=",",dec=".", type="liability")
LoB_tmp$fits<-fits
I.Severity$Scenarios$LoBs<-c(I.Severity$Scenarios$LoBs,list(LoB_tmp))

# increments multi lob loop
LoB_step2<<-LoB_step2+1

# For AoC
if(id_run == "1.1"){
  Input_parameters_1.1   <- Summary_of_Input_parameters.addNew(Input_parameters_1.1, c(paste("Chosen Severity Custom Distribution for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))
}
if(id_run == "1.2"){
  Input_parameters_1.2   <- Summary_of_Input_parameters.addNew(Input_parameters_1.2, c(paste("Chosen Severity Custom Distribution for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))
}
if(id_run == "1.3"){
  Input_parameters_1.2   <- Summary_of_Input_parameters.addNew(Input_parameters_1.3, c(paste("Chosen Severity Custom Distribution for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))
}
if(id_run == "1.4"){
  Input_parameters_1.4   <- Summary_of_Input_parameters.addNew(Input_parameters_1.4, c(paste("Chosen Severity Custom Distribution for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))
}
if(id_run == "2"){
  Input_parameters_2   <- Summary_of_Input_parameters.addNew(Input_parameters_2, c(paste("Chosen Severity Custom Distribution for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))
}
if(id_run == "3"){
  Input_parameters_3   <- Summary_of_Input_parameters.addNew(Input_parameters_3, c(paste("Chosen Severity Custom Distribution for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))
}
if(id_run == "4"){
  Input_parameters_4   <- Summary_of_Input_parameters.addNew(Input_parameters_4, c(paste("Chosen Severity Custom Distribution for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))
}
if(id_run == "5"){
  Input_parameters_5   <- Summary_of_Input_parameters.addNew(Input_parameters_5, c(paste("Chosen Severity Custom Distribution for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))
}
if(id_run == "6"){
  Input_parameters_6   <- Summary_of_Input_parameters.addNew(Input_parameters_6, c(paste("Chosen Severity Custom Distribution for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))
}
if(id_run == "7"){
  Input_parameters_7   <- Summary_of_Input_parameters.addNew(Input_parameters_7, c(paste("Chosen Severity Custom Distribution for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))
}
if(id_run == "Central"){
  Input_parameters   <- Summary_of_Input_parameters.addNew(Input_parameters, c(paste("Chosen Severity Custom Distribution for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))
}

destroy(c("fits", "tmp_error"))

print(paste("Severity calibration LoB:", LoB_tmp$LoB,"completed.",sep=" "))

