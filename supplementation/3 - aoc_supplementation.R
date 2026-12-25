supplementation_action_for_aoc <- function()
{
  
  if(run_indice <=length(Zones_simu_results) & LoB_step1==0 & LoB_step2==0)
  {
    
    source(paste0(app_dir,"/supplementation/3 - fit_frequency.R"))
    source(paste0(app_dir,"/supplementation/3 - fit_scenar_param.R"))
    
    if(exists("LoB_step1temp"))
    {
      LoB_step1 <<- LoB_step1temp
    }
    if(exists("LoB_step2temp"))
    {
      LoB_step2 <<- LoB_step2temp
    }
    
    source(paste0(app_dir,"/supplementation/3 - fit_scenar_poisson.R"))
    source(paste0(app_dir,"/supplementation/3 - fit_scenar_negbin.R"))
    source(paste0(app_dir,"/supplementation/3 - scenar_graphicalfunctions.R"))
  }
  
  if(LoB_step1!=0)
  {
    if(LoB_step1<=length(lob_names_fit))
    {
      source(paste0(app_dir,"/supplementation/3 - fit_scenar.R"))
      
      # For AoC : replacement of SUPPP showing table
      {
        
        if(LoB_step1!=0){
          
          # For AoC : for Central run, we keep the Step 7 distribution selection
          if(id_run == "Central"){
            tmp_dist_lob <- dist_for_central[cpt]
            cpt          <- cpt+1
            cpt          <<- cpt
          }else{
            
            #For AoC : for others runs, we take the CSV containing the old distribution used for supplementation for each Lob
            old_distribution <- fread(paste0(AOC_folder, "/Input_supplementation_dist.csv"))
            
            #For AoC : the distribution used is the old distribution for the lob x
            tmp_dist_lob <- old_distribution$Dist[which(old_distribution$LoBName == lob_names_fit[LoB_step1])]
            tmp_dist_lob <- ifelse(tmp_dist_lob == "Lognormale", "1/ NB - Lognormale", 
                                   ifelse(tmp_dist_lob == "Weibull", "2/ NB - Weibull",
                                          ifelse(tmp_dist_lob == "Generalized Pareto", "3/ NB - Generalized Pareto","4/ NB - Pareto Right Truncated")))
          
          }

          LoB_tmp$Distribution <<- tmp_dist_lob
          
          rm(old_distribution, tmp_dist_lob)
          gc()
          
          LoB_tmp$Sev          <- fits[[as.integer(substr(LoB_tmp$Distribution,1,1))]]$Sev
          LoB_tmp              <<- LoB_tmp
          
          write.distr(LoB_tmp$Sev,paste(global_output,paste0("/Outputs/2.Severity/Supp_", id_run,"/Severity_"),LoB_tmp$LoB,".csv",sep=""),sep=",",dec=".", type="liability")
          
          LoB_tmp$fits              <<- fits
          I.Severity$Scenarios$LoBs <<- c(I.Severity$Scenarios$LoBs,list(LoB_tmp))
          LoB_tmp                   <<- LoB_tmp
          
          if (id_run == "1.1")     {Input_parameters_1.1  <<- Summary_of_Input_parameters.addNew(Input_parameters_1.1, c(paste("Choosen Severity Scenario Model for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))}
          if (id_run == "1.2")     {Input_parameters_1.2  <<- Summary_of_Input_parameters.addNew(Input_parameters_1.2, c(paste("Choosen Severity Scenario Model for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))}
          if (id_run == "1.3")     {Input_parameters_1.3  <<- Summary_of_Input_parameters.addNew(Input_parameters_1.3, c(paste("Choosen Severity Scenario Model for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))}
          if (id_run == "1.4")     {Input_parameters_1.4  <<- Summary_of_Input_parameters.addNew(Input_parameters_1.4, c(paste("Choosen Severity Scenario Model for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))}
          if (id_run == "2")       {Input_parameters_2  <<- Summary_of_Input_parameters.addNew(Input_parameters_2, c(paste("Choosen Severity Scenario Model for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))}
          if (id_run == "3")       {Input_parameters_3  <<- Summary_of_Input_parameters.addNew(Input_parameters_3, c(paste("Choosen Severity Scenario Model for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))}
          if (id_run == "4")       {Input_parameters_4  <<- Summary_of_Input_parameters.addNew(Input_parameters_4, c(paste("Choosen Severity Scenario Model for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))}
          if (id_run == "5")       {Input_parameters_5  <<- Summary_of_Input_parameters.addNew(Input_parameters_5, c(paste("Choosen Severity Scenario Model for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))}
          if (id_run == "6")       {Input_parameters_6  <<- Summary_of_Input_parameters.addNew(Input_parameters_6, c(paste("Choosen Severity Scenario Model for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))}
          if (id_run == "Central") {Input_parameters  <<- Summary_of_Input_parameters.addNew(Input_parameters, c(paste("Choosen Severity Scenario Model for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))}
          
          destroy(c("fits", "tmp_error","lob_freq_info"))
          print(paste("Severity calibration LoB:", LoB_tmp$LoB,"completed.",sep=" "))
          
          LoB_step1 <<- LoB_step1 + 1
          
          supplementation_action_for_aoc()
          
        }else{
          
          source(paste0(app_dir,"/supplementation/3 - fit_frequency.R"))
          source(paste0(app_dir,"/supplementation/3 - fit_scenar_param.R"))
          source(paste0(app_dir,"/supplementation/3 - fit_scenar_poisson.R"))
          source(paste0(app_dir,"/supplementation/3 - fit_scenar_negbin.R"))
          source(paste0(app_dir,"/supplementation/3 - scenar_graphicalfunctions.R"))
          print("Supplementation done.")
          
        }
      }
    }
  }
  
  if(LoB_step1>length(lob_names_fit))
  {
    run_indice<<-run_indice+1
    LoB_step1<<-0
  }
  
  if(run_indice >length(Zones_simu_results) & LoB_step1==0)
  {
    run_indice <<- run_indice - 1
    
    source(paste0(app_dir,"/supplementation/3 - save_inputs.R"))
    source(paste0(app_dir,"/supplementation/3 - random_loss_generator.R"))
    source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
    source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
    
    if(id_run == "Central"){
      showModal(modalDialog(
        title     = "YELT Done",
        easyClose = T,
        footer    = NULL
      ))
    }
  }
}

# For AoC : Step 1.1
if(id_run == "1.1"){
    
    set.seed(0)
    
    O.Main <- list() 
    
    # For AoC : we take the olds parameters
    Input.format  <<- old_Input.format
    I.Main$Folder <- old_supp_folder
    
    dir.create(paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)),recursive = T)
    file.copy(paste(I.Main$Folder,dir(I.Main$Folder,pattern = ".csv"),sep="/"), paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)), overwrite = TRUE)
    
    I.Main <<- I.Main
    
    # For AoC : we take the olds parameters
    corr_prop_oth <<- old_corr_prop_oth
    
    # For AoC : we save inputs
    Input_parameters_1.1$VALUE[27] <- old_corr_prop_oth
    Input_parameters_1.1$VALUE[28] <- Input.format
    Input_parameters_1.1           <<- Input_parameters_1.1
    
    GP       <<- list(input = NULL)
    GP$input <- switch(Input.format,
                       "English" = list(sep = ",",dec = "."),
                       "French" = list(sep = ";", dec = ","),
                       "German" = list(sep = ";", dec = "."))
    GP       <<- GP
    
    print("Supplementation user parameters filled")
    
    source(paste0(app_dir,"/supplementation/3 - datatreatment.R"))
    
    run_indice <<- 1
    LoB_step1  <<- 0
    LoB_step2  <<- 0
    
    #For AoC : we call the supplementation action for aoc steps
    supplementation_action_for_aoc()
    
    if(LoB_step2>0)
    {
      while(LoB_step2 <= length(lob_names_custom))
      {
        source(paste0(app_dir,"/supplementation/3 - fit_custom.R"))
        LoB_step2 <<- LoB_step2 + 1
      }
      
      source(paste0(app_dir,"/supplementation/3 - save_inputs.R"))
      source(paste0(app_dir,"/supplementation/3 - random_loss_generator.R"))
      source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
      source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
    }
}

# For AoC : Step 1.2
if(id_run == "1.2"){

  set.seed(0)
  
  O.Main <- list() 
  
  Input.format  <<- old_Input.format
  I.Main$Folder <- old_supp_folder
  
  dir.create(paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)),recursive = T)
  file.copy(paste(I.Main$Folder,dir(I.Main$Folder,pattern = ".csv"),sep="/"), paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)), overwrite = TRUE)
  
  I.Main <<- I.Main
  
  corr_prop_oth <<- old_corr_prop_oth
  
  Input_parameters_1.2$VALUE[27] <- old_corr_prop_oth
  Input_parameters_1.2$VALUE[28] <- Input.format
  Input_parameters_1.2           <<- Input_parameters_1.2
  
  GP       <<- list(input = NULL)
  GP$input <- switch(Input.format,
                     "English" = list(sep = ",",dec = "."),
                     "French" = list(sep = ";", dec = ","),
                     "German" = list(sep = ";", dec = "."))
  GP       <<- GP
  
  print("Supplementation user parameters filled")
  
  source(paste0(app_dir,"/supplementation/3 - datatreatment.R"))
  
  run_indice <<- 1
  LoB_step1  <<- 0
  LoB_step2  <<- 0
  
  supplementation_action_for_aoc()
  
  if(LoB_step2>0)
  {
    while(LoB_step2 <= length(lob_names_custom))
    {
      source(paste0(app_dir,"/supplementation/3 - fit_custom.R"))
      LoB_step2 <<- LoB_step2 + 1
    }
    
    source(paste0(app_dir,"/supplementation/3 - save_inputs.R"))
    source(paste0(app_dir,"/supplementation/3 - random_loss_generator.R"))
    source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
    source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
  }
}

# For AoC : Step 1.3
if(id_run == "1.3"){
  
  set.seed(0)
  
  O.Main <- list() 
  
  Input.format  <<- old_Input.format
  I.Main$Folder <- old_supp_folder
  
  dir.create(paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)),recursive = T)
  file.copy(paste(I.Main$Folder,dir(I.Main$Folder,pattern = ".csv"),sep="/"), paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)), overwrite = TRUE)
  
  I.Main <<- I.Main
  
  corr_prop_oth <<- old_corr_prop_oth
  
  Input_parameters_1.3$VALUE[27] <- old_corr_prop_oth
  Input_parameters_1.3$VALUE[28] <- Input.format
  Input_parameters_1.3           <<- Input_parameters_1.3
  
  GP       <<- list(input = NULL)
  GP$input <- switch(Input.format,
                     "English" = list(sep = ",",dec = "."),
                     "French" = list(sep = ";", dec = ","),
                     "German" = list(sep = ";", dec = "."))
  GP       <<- GP
  
  print("Supplementation user parameters filled")
  
  source(paste0(app_dir,"/supplementation/3 - datatreatment.R"))
  
  run_indice <<- 1
  LoB_step1  <<- 0
  LoB_step2  <<- 0
  
  supplementation_action_for_aoc()
  
  if(LoB_step2>0)
  {
    while(LoB_step2 <= length(lob_names_custom))
    {
      source(paste0(app_dir,"/supplementation/3 - fit_custom.R"))
      LoB_step2 <<- LoB_step2 + 1
    }
    
    source(paste0(app_dir,"/supplementation/3 - save_inputs.R"))
    source(paste0(app_dir,"/supplementation/3 - random_loss_generator.R"))
    source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
    source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
  }
}

# For AoC : Step 1.4
if(id_run == "1.4"){
  
  set.seed(0)
  
  O.Main <- list() 
  
  Input.format  <<- old_Input.format
  I.Main$Folder <- old_supp_folder
  
  dir.create(paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)),recursive = T)
  file.copy(paste(I.Main$Folder,dir(I.Main$Folder,pattern = ".csv"),sep="/"), paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)), overwrite = TRUE)
  
  I.Main <<- I.Main
  
  corr_prop_oth <<- old_corr_prop_oth
  
  Input_parameters_1.4$VALUE[27] <- old_corr_prop_oth
  Input_parameters_1.4$VALUE[28] <- Input.format
  Input_parameters_1.4           <<- Input_parameters_1.4
  
  GP       <<- list(input = NULL)
  GP$input <- switch(Input.format,
                     "English" = list(sep = ",",dec = "."),
                     "French" = list(sep = ";", dec = ","),
                     "German" = list(sep = ";", dec = "."))
  GP       <<- GP
  
  print("Supplementation user parameters filled")
  
  source(paste0(app_dir,"/supplementation/3 - datatreatment.R"))
  
  run_indice <<- 1
  LoB_step1  <<- 0
  LoB_step2  <<- 0
  
  supplementation_action_for_aoc()
  
  if(LoB_step2>0)
  {
    while(LoB_step2 <= length(lob_names_custom))
    {
      source(paste0(app_dir,"/supplementation/3 - fit_custom.R"))
      LoB_step2 <<- LoB_step2 + 1
    }
    
    source(paste0(app_dir,"/supplementation/3 - save_inputs.R"))
    source(paste0(app_dir,"/supplementation/3 - random_loss_generator.R"))
    source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
    source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
  }
}

# For AoC : Step 2
if(id_run == "2"){
  
  set.seed(0)
  
  O.Main <- list() 
  
  Input.format  <<- old_Input.format
  I.Main$Folder <- old_supp_folder
  
  dir.create(paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)),recursive = T)
  file.copy(paste(I.Main$Folder,dir(I.Main$Folder,pattern = ".csv"),sep="/"), paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)), overwrite = TRUE)
  
  I.Main <<- I.Main
  
  corr_prop_oth <<- old_corr_prop_oth
  
  Input_parameters_2$VALUE[27] <- old_corr_prop_oth
  Input_parameters_2$VALUE[28] <- Input.format
  Input_parameters_2           <<- Input_parameters_2
  
  GP       <<- list(input = NULL)
  GP$input <- switch(Input.format,
                     "English" = list(sep = ",",dec = "."),
                     "French" = list(sep = ";", dec = ","),
                     "German" = list(sep = ";", dec = "."))
  GP       <<- GP
  
  print("Supplementation user parameters filled")
  
  source(paste0(app_dir,"/supplementation/3 - datatreatment.R"))
  
  run_indice <<- 1
  LoB_step1  <<- 0
  LoB_step2  <<- 0
  
  supplementation_action_for_aoc()
  
  if(LoB_step2>0)
  {
    while(LoB_step2 <= length(lob_names_custom))
    {
      source(paste0(app_dir,"/supplementation/3 - fit_custom.R"))
      LoB_step2 <<- LoB_step2 + 1
    }
    
    source(paste0(app_dir,"/supplementation/3 - save_inputs.R"))
    source(paste0(app_dir,"/supplementation/3 - random_loss_generator.R"))
    source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
    source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
  }
}

# For AoC : Step 3
if(id_run == "3"){
  
  set.seed(0)
  
  O.Main <- list() 
  
  Input.format  <<- old_Input.format
  I.Main$Folder <- old_supp_folder
  
  dir.create(paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)),recursive = T)
  file.copy(paste(I.Main$Folder,dir(I.Main$Folder,pattern = ".csv"),sep="/"), paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)), overwrite = TRUE)
  
  I.Main <<- I.Main
  
  corr_prop_oth <<- old_corr_prop_oth
  
  Input_parameters_3$VALUE[27] <- old_corr_prop_oth
  Input_parameters_3$VALUE[28] <- Input.format
  Input_parameters_3           <<- Input_parameters_3
  
  GP       <<- list(input = NULL)
  GP$input <- switch(Input.format,
                     "English" = list(sep = ",",dec = "."),
                     "French" = list(sep = ";", dec = ","),
                     "German" = list(sep = ";", dec = "."))
  GP       <<- GP
  
  print("Supplementation user parameters filled")
  
  source(paste0(app_dir,"/supplementation/3 - datatreatment.R"))
  
  run_indice <<- 1
  LoB_step1  <<- 0
  LoB_step2  <<- 0
  
  supplementation_action_for_aoc()
  
  if(LoB_step2>0)
  {
    while(LoB_step2 <= length(lob_names_custom))
    {
      source(paste0(app_dir,"/supplementation/3 - fit_custom.R"))
      LoB_step2 <<- LoB_step2 + 1
    }
    
    source(paste0(app_dir,"/supplementation/3 - save_inputs.R"))
    source(paste0(app_dir,"/supplementation/3 - random_loss_generator.R"))
    source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
    source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
  }
}

# For AoC : Step 4
if(id_run == "4"){
  
  set.seed(0)
  
  O.Main <- list() 
  
  Input.format  <<- old_Input.format
  I.Main$Folder <- old_supp_folder
  
  dir.create(paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)),recursive = T)
  file.copy(paste(I.Main$Folder,dir(I.Main$Folder,pattern = ".csv"),sep="/"), paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)), overwrite = TRUE)
  
  I.Main <<- I.Main
  
  corr_prop_oth <<- old_corr_prop_oth
  
  Input_parameters_4$VALUE[27] <- old_corr_prop_oth
  Input_parameters_4$VALUE[28] <- Input.format
  Input_parameters_4           <<- Input_parameters_4
  
  GP       <<- list(input = NULL)
  GP$input <- switch(Input.format,
                     "English" = list(sep = ",",dec = "."),
                     "French" = list(sep = ";", dec = ","),
                     "German" = list(sep = ";", dec = "."))
  GP       <<- GP
  
  print("Supplementation user parameters filled")
  
  source(paste0(app_dir,"/supplementation/3 - datatreatment.R"))
  
  run_indice <<- 1
  LoB_step1  <<- 0
  LoB_step2  <<- 0
  
  supplementation_action_for_aoc()
  
  if(LoB_step2>0)
  {
    while(LoB_step2 <= length(lob_names_custom))
    {
      source(paste0(app_dir,"/supplementation/3 - fit_custom.R"))
      LoB_step2 <<- LoB_step2 + 1
    }
    
    source(paste0(app_dir,"/supplementation/3 - save_inputs.R"))
    source(paste0(app_dir,"/supplementation/3 - random_loss_generator.R"))
    source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
    source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
  }
}

# For AoC : Step 5
if(id_run == "5"){
  
  set.seed(0)
  
  O.Main <- list() 
  
  Input.format  <<- old_Input.format
  I.Main$Folder <- old_supp_folder
  
  dir.create(paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)),recursive = T)
  file.copy(paste(I.Main$Folder,dir(I.Main$Folder,pattern = ".csv"),sep="/"), paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)), overwrite = TRUE)
  
  I.Main <<- I.Main
  
  corr_prop_oth <<- old_corr_prop_oth
  
  Input_parameters_5$VALUE[27] <- old_corr_prop_oth
  Input_parameters_5$VALUE[28] <- Input.format
  Input_parameters_5           <<- Input_parameters_5
  
  GP       <<- list(input = NULL)
  GP$input <- switch(Input.format,
                     "English" = list(sep = ",",dec = "."),
                     "French" = list(sep = ";", dec = ","),
                     "German" = list(sep = ";", dec = "."))
  GP       <<- GP
  
  print("Supplementation user parameters filled")
  
  source(paste0(app_dir,"/supplementation/3 - datatreatment.R"))
  
  run_indice <<- 1
  LoB_step1  <<- 0
  LoB_step2  <<- 0
  
  supplementation_action_for_aoc()
  
  if(LoB_step2>0)
  {
    while(LoB_step2 <= length(lob_names_custom))
    {
      source(paste0(app_dir,"/supplementation/3 - fit_custom.R"))
      
      LoB_step2 <<- LoB_step2 + 1
    }
    
    source(paste0(app_dir,"/supplementation/3 - save_inputs.R"))
    source(paste0(app_dir,"/supplementation/3 - random_loss_generator.R"))
    source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
    source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
  }
}

# For AoC : Step 6
if(id_run == "6"){
  
  set.seed(0)
  
  O.Main <- list() 
  
  Input.format  <<- old_Input.format
  I.Main$Folder <- old_supp_folder
  
  dir.create(paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)),recursive = T)
  file.copy(paste(I.Main$Folder,dir(I.Main$Folder,pattern = ".csv"),sep="/"), paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)), overwrite = TRUE)
  
  I.Main <<- I.Main
  
  corr_prop_oth <<- old_corr_prop_oth
  
  Input_parameters_6$VALUE[27] <- old_corr_prop_oth
  Input_parameters_6$VALUE[28] <- Input.format
  Input_parameters_6           <<- Input_parameters_6
  
  GP       <<- list(input = NULL)
  GP$input <- switch(Input.format,
                     "English" = list(sep = ",",dec = "."),
                     "French" = list(sep = ";", dec = ","),
                     "German" = list(sep = ";", dec = "."))
  GP       <<- GP
  
  print("Supplementation user parameters filled")
  
  source(paste0(app_dir,"/supplementation/3 - datatreatment.R"))
  
  run_indice <<- 1
  LoB_step1  <<- 0
  LoB_step2  <<- 0
  
  supplementation_action_for_aoc()
  
  if(LoB_step2>0)
  {
    while(LoB_step2 <= length(lob_names_custom))
    {
      source(paste0(app_dir,"/supplementation/3 - fit_custom.R"))
      
      LoB_step2 <<- LoB_step2 + 1
    }
    
    source(paste0(app_dir,"/supplementation/3 - save_inputs.R"))
    source(paste0(app_dir,"/supplementation/3 - random_loss_generator.R"))
    source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
    source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
  }
}

# For AoC : Step Central
if(id_run == "Central"){
  
  set.seed(0)
  
  O.Main <- list() 
  
  Input.format  <<- new_Input.format
  I.Main$Folder <- new_suppf_supp_folder
  
  dir.create(paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)),recursive = T)
  file.copy(paste(I.Main$Folder,dir(I.Main$Folder,pattern = ".csv"),sep="/"), paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)), overwrite = TRUE)
  
  I.Main <<- I.Main
  
  corr_prop_oth <<- new_corr_prop_oth
  
  Input_parameters$VALUE[27] <- corr_prop_oth
  Input_parameters$VALUE[28] <- Input.format
  Input_parameters           <<- Input_parameters
  
  GP       <<- list(input = NULL)
  GP$input <- switch(Input.format,
                     "English" = list(sep = ",",dec = "."),
                     "French" = list(sep = ";", dec = ","),
                     "German" = list(sep = ";", dec = "."))
  GP       <<- GP
  
  print("Supplementation user parameters filled")
  
  source(paste0(app_dir,"/supplementation/3 - datatreatment.R"))
  
  run_indice <<- 1
  LoB_step1  <<- 0
  LoB_step2  <<- 0
  
  supplementation_action_for_aoc()
  
  if(LoB_step2>0)
  {
    while(LoB_step2 <= length(lob_names_custom))
    {
      source(paste0(app_dir,"/supplementation/3 - fit_custom.R"))
      
      LoB_step2 <<- LoB_step2 + 1
    }
    
    source(paste0(app_dir,"/supplementation/3 - save_inputs.R"))
    source(paste0(app_dir,"/supplementation/3 - random_loss_generator.R"))
    source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
    source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
  }
}
