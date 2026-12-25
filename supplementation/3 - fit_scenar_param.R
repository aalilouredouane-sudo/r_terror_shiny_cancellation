#__________________________________Inputing Parameters__________________________________
#1) defining input of average
#2) defining input of variance (in case of a binomial negative)
#______________________________________________________________________________________

#################### For AoC : new folders for outputs
GF_dirOutput(main_folder=global_output, dir=c("Inputs",
                                              "Outputs","Outputs/1.Frequency", paste0("Outputs/1.Frequency/Supp_", id_run),
                                              "Outputs/2.Severity",paste0("Outputs/2.Severity/Supp_", id_run),
                                              "Outputs/3.Reporting", paste0("Outputs/3.Reporting/Supp_", id_run)));

full_graphs<-FALSE
I.Frequency$Scenarios$fit <- list();

YELT=Zones_simu_results[[run_indice]]

# keeps only non-zero loss events for the supplementation part.
# we have YELT_no_attack+ YELT_no_loss + YELT_pos == YELT
YELT_pos=copy(YELT)
YELT_pos=YELT_pos[YELT_pos$TOTAL_LOSS>0,]
YELT_no_attacks=YELT[YELT$AREA=="No_attacks",]
YELT_no_loss=YELT[YELT$AREA!="No_attacks" & YELT$TOTAL_LOSS==0,]

#0) computation of the average and sd of the frequency
YELT_2=copy(YELT)
YELT_2$indic_event=1*(YELT_2$TOTAL_LOSS>0)
tmp_nb_event<-YELT_2[,sum(indic_event),keyby=YEAR][,V1]

#1) defining input of average
I.Frequency$Scenarios$fit$mean <- mean(tmp_nb_event)

#2) defining input of variance (in case of a binomial negative
I.Frequency$Scenarios$fit$var <- var(tmp_nb_event)

rm(YELT,YELT2,tmp_nb_event)
gc()


#__________________________________Write Frequency__________________________________
#1) writing outputs & files
#2) clearing unsued variables
#______________________________________________________________________________________

I.Frequency$Scenarios$Distribution<-ifelse(I.Frequency$Scenarios$fit$mean>=I.Frequency$Scenarios$fit$var,"Poisson","Negative Binomial")

I.Frequency$Scenarios$Freq <- writeFrequency(I.Frequency$Scenarios$Distribution, I.Frequency$Scenarios$fit, "Scenarios")

# GUI Input parameters

# For AoC
if(id_run == "1.1"){
  Input_parameters_1.1   <- Summary_of_Input_parameters.addNew(Input_parameters_1.1, c("Frequency distribution", "Average scenario mean", "Scenario Variance"), c(I.Frequency$Scenario$Distribution,I.Frequency$Scenarios$fit$mean,I.Frequency$Scenarios$fit$var))
}
if(id_run == "1.2"){
  Input_parameters_1.2   <- Summary_of_Input_parameters.addNew(Input_parameters_1.2, c("Frequency distribution", "Average scenario mean", "Scenario Variance"), c(I.Frequency$Scenario$Distribution,I.Frequency$Scenarios$fit$mean,I.Frequency$Scenarios$fit$var))
}
if(id_run == "1.3"){
  Input_parameters_1.3   <- Summary_of_Input_parameters.addNew(Input_parameters_1.3, c("Frequency distribution", "Average scenario mean", "Scenario Variance"), c(I.Frequency$Scenario$Distribution,I.Frequency$Scenarios$fit$mean,I.Frequency$Scenarios$fit$var))
}
if(id_run == "1.4"){
  Input_parameters_1.4   <- Summary_of_Input_parameters.addNew(Input_parameters_1.4, c("Frequency distribution", "Average scenario mean", "Scenario Variance"), c(I.Frequency$Scenario$Distribution,I.Frequency$Scenarios$fit$mean,I.Frequency$Scenarios$fit$var))
}
if(id_run == "2"){
  Input_parameters_2   <- Summary_of_Input_parameters.addNew(Input_parameters_2, c("Frequency distribution", "Average scenario mean", "Scenario Variance"), c(I.Frequency$Scenario$Distribution,I.Frequency$Scenarios$fit$mean,I.Frequency$Scenarios$fit$var))
}
if(id_run == "3"){
  Input_parameters_3   <- Summary_of_Input_parameters.addNew(Input_parameters_3, c("Frequency distribution", "Average scenario mean", "Scenario Variance"), c(I.Frequency$Scenario$Distribution,I.Frequency$Scenarios$fit$mean,I.Frequency$Scenarios$fit$var))
}
if(id_run == "4"){
  Input_parameters_4   <- Summary_of_Input_parameters.addNew(Input_parameters_4, c("Frequency distribution", "Average scenario mean", "Scenario Variance"), c(I.Frequency$Scenario$Distribution,I.Frequency$Scenarios$fit$mean,I.Frequency$Scenarios$fit$var))
}
if(id_run == "5"){
  Input_parameters_5   <- Summary_of_Input_parameters.addNew(Input_parameters_5, c("Frequency distribution", "Average scenario mean", "Scenario Variance"), c(I.Frequency$Scenario$Distribution,I.Frequency$Scenarios$fit$mean,I.Frequency$Scenarios$fit$var))
}
if(id_run == "6"){
  Input_parameters_6   <- Summary_of_Input_parameters.addNew(Input_parameters_6, c("Frequency distribution", "Average scenario mean", "Scenario Variance"), c(I.Frequency$Scenario$Distribution,I.Frequency$Scenarios$fit$mean,I.Frequency$Scenarios$fit$var))
}
if(id_run == "7"){
  Input_parameters_7   <- Summary_of_Input_parameters.addNew(Input_parameters_7, c("Frequency distribution", "Average scenario mean", "Scenario Variance"), c(I.Frequency$Scenario$Distribution,I.Frequency$Scenarios$fit$mean,I.Frequency$Scenarios$fit$var))
}
if(id_run == "Central"){
  Input_parameters   <- Summary_of_Input_parameters.addNew(Input_parameters, c("Frequency distribution", "Average scenario mean", "Scenario Variance"), c(I.Frequency$Scenario$Distribution,I.Frequency$Scenarios$fit$mean,I.Frequency$Scenarios$fit$var))
}

I.Severity$Scenarios$Freq <- I.Frequency$Scenarios$Freq
I.Severity$Scenarios$Scenarios1 <-I.Main$MLScenarios$Scenarios
I.Severity$Scenarios$Scenarios2 <-I.Main$MLScenarios$Scenarios_custom
I.Severity$Scenarios$Severity_correlation <-I.Main$MLScenarios$Severity_correlation
I.Severity$Scenarios$LoBs<-list()


if ( length(lob_names_fit) > 0 ) {
  LoB_step1temp<<-1
}
if ( length(lob_names_custom) > 0 ) {
  LoB_step2temp<<-1
}
I.Severity <<- I.Severity
I.Frequency <<- I.Frequency


