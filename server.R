#-----------------------------------------------------Packages necessary & Planning BEFORE FUNCTION SERVOR-------------------------     --------------------------------------------------------------------------------
# required_packages <- c("compiler","data.table","DT","doParallel","dplyr","sqldf","shiny","shinyFiles","shinythemes","shinyWidgets","rmarkdown","flexdashboard","plotly","readxl","openxlsx","ggplot2","shinycssloaders","fastmap" ,"rstudioapi")
required_packages <- c("uuid","bigstatsr","bit64","compiler","data.table","DistributionS4","doParallel","doSNOW","dplyr","DT","evir","fastmap","flexdashboard","foreach","ggplot2","gridExtra","htmlwidgets","leaflet","maps","matrixcalc","openxlsx","parallel",
                       #"plotly","tibble"
                       "raster","RColorBrewer","readxl","rlist","rmarkdown","rstudioapi","SearchTrees","shiny","shinycssloaders","shinyFiles","shinythemes","shinyWidgets","sp","sqldf","stringr")

lapply(required_packages,library,character.only=T)

options(scipen = 20,shiny.maxRequestSize=10000*1024^2)

#dirname(rstudioapi::getSourceEditorContext()$path) 
#Path
app_dir <<- getwd()

#FUNCTION DYNAMISM
server <- function(input, output,session) {
 
  hideTab(inputId = "nav_tab", target = "tab_start")
  hideTab(inputId = "nav_tab", target = "tab_fill_mapping")
  hideTab(inputId = "nav_tab", target = "tab_icd")
  hideTab(inputId = "nav_tab", target = "tab_elt")
  hideTab(inputId = "nav_tab", target = "tab_yelt")
  hideTab(inputId = "nav_tab", target = "tab_data_visu")
  hideTab(inputId = "nav_tab", target = "tab_suppf")
  hideTab(inputId = "nav_tab", target = "tab_suppp")

  output$versions <- DT::renderDT(
    { 
      table      <- as.data.frame(fread("www/log.csv"))
      table$Date <- as.Date(table$Date,format="%d/%m/%Y")
      
      table[order(table$Date,decreasing = TRUE),]
    }
  )
  
  #GET BACK VOLUMES OF USER
  volumes <- getVolumes()() 
  
  ##NEW
  shinyDirChoose(input, 'house_browse', roots=volumes, filetypes=c('', 'txt'))
  
  observeEvent(input$house_browse, {
    if(!is.null(input$house_browse)){
      print(parseDirPath(volumes, input$house_browse))
      updateTextInput(session,'house_output_global',value=paste0(parseDirPath(volumes, input$house_browse),"/"))
    }
  })

  shinyDirChoose(input, 'icd_browse_', roots=volumes, filetypes=c('', 'txt'))
  
  observeEvent(input$icd_browse_, {
    if(!is.null(input$icd_browse_)){
      print(parseDirPath(volumes, input$icd_browse_))
      updateTextInput(session,'icd_expo_folder',value=paste0(parseDirPath(volumes, input$icd_browse_),"/"))
    }
  })
  
  #Table Lob
  tableData1 = reactiveValues(dtv = as.data.frame(matrix(nrow=4,ncol = 3)))
  tableData2 = reactiveValues(dlv = as.data.frame(matrix(nrow=2,ncol = 6)))

  observeEvent(input$rm_gc, {
    rm(list = ls())
    gc()
    
    showModal(modalDialog(
      title      = "The R environment has been erased, and its allocated memory has been freed",
      easyClose  = T,
      footer     = NULL
    ))
  })
  
  observeEvent(input$exit, {
    stopApp()
  })
  
  observeEvent(input$house_button_autofill, {
    if(!is.null(input$template_csv))
    {
      all_inputs_csv <- data.frame(fread(input$template_csv$datapath))
      autofill_input(all_inputs_csv)
      
      showModal(modalDialog(
        title     = "All your inputs are filled",
        easyClose = T,
        footer    = NULL
      ))
    }else{
      showModal(modalDialog(
        title     = "No csv found or wrong path",
        easyClose = T,
        footer    = NULL
      ))
    }
  })
  
  observeEvent(input$house_button, {
    UUID_output <<- format(Sys.time(), "%d-%m-%y_%H-%M-%S")
    dir.create(paste(input$house_output_global,UUID_output,sep= "/"))
    
    options(warn = -1)
    
    showTab(inputId = "nav_tab", target = "tab_start")
    updateTabsetPanel(session, "nav_tab",selected = "tab_start")
  })
  
  #Launch Button from START TAB
  observeEvent(input$start_launch, {
    
    #global_output <<- input$house_output_global
    global_output <<- paste(input$house_output_global,UUID_output,sep= "/")
    
    #Initailization 
    source(paste0(app_dir,"/start/0 - inialization_variable.R"))
    source(paste0(app_dir,"/start/0 - functions_load_gross_clymene_exposure.R"))    
    
    # For AOC : Get back variable from GUI Start (Boolean for AoC Run and for ELT Step AoC folder)
    AOC   <<- input$aoc_check
    ELT1x <<- input$aoc_1x_check
    
    #Get back variable from GUI START
    Import      <<- input$start_check_import
    ELT         <<- input$start_check_elt
    YELT        <<- input$start_check_yelt
    entity_name <<- input$start_iso_name
    peril_type  <<- input$start_choice_type
    data_visu <<- input$start_check_data_visualisation
    
    if (peril_type == "Terrorism")
    {
      peril_type <<- "TE"
    }else{
      peril_type <<- "CF"
    }
    
    local_currency <<- input$start_currency
    
    # For AOC : Change in valid run option for Analyse of Change (we cannot run YELT when ELT folders for AoC is unavailable)
    valid_run_options <- (!((ELT==FALSE & ((Import == YELT)==TRUE))|(AOC=='Yes' & ((ELT1x=='No' & ELT==FALSE) & YELT==TRUE)) | (AOC == 'Yes' & Import == TRUE & input$FY_N_1_input =="")))|data_visu==TRUE
    
    Conflagration_peril <<- 1
   
    #Launch Run if choices are ok
    if(valid_run_options)
    {
      
      # For AOC : Get back variable from N-1 folder and initialization of some variables
      if(AOC == "Yes")
      {
        
        # FY N-1 folder
        AOC_folder <<- input$FY_N_1_input
        
        # FY N-1 parameters
        old_inputs <<- list.files(path=AOC_folder, pattern="Input_parameters", full.names=TRUE)
        
        # FY N-1 sub-folders (old maps, old hazard and old supplementation LoB)
        old_geog_area   <<- paste0(AOC_folder, "/old_areas")
        old_hazard_gen  <<- paste0(AOC_folder, "/old_hazard")
        old_supp_folder <<- paste0(AOC_folder, "/old_supplementation")
        
        tmp_aoc <<- fread(file = old_inputs)
        
        # Get back variable from Input parameter file for ELT Step
        old_DR_cap              <<- as.double(tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Property structure total DR threshold")])
        old_TNT_sim_resolution  <<- as.integer(tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "ELT tonnage resolution")])
        old_sto_location_trials <<- as.double(tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Square map resolution")])
        
        old_industrial_site_range      <<- as.double(tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Industrial site surface")])
        old_industrial_site_resolution <<- as.double(tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Industrial site resolution")])
        
        # Get back variable from Input parameter file for YELT Step
        old_TNT_floor    <<- as.double(tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Lower hazard severity threshold")]) 
        old_adj_factor_1 <<- as.double(tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "PGF")])
        old_adj_factor_2 <<- as.double(tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "PEA")])
        old_adj_factor_3 <<- as.double(tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "DQR")])
        old_DQR_factor   <<- (1+old_adj_factor_1)*(1+old_adj_factor_2)*(1+old_adj_factor_3)
        
        old_YELT_trial_full_size      <<- as.double(tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "YELT full size")])
        old_loss_materiality_treshold <<- as.double(tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Loss materiality threshold")])
        old_enable_weights            <<- as.integer(tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Enable weights")])
        old_YELT_interpolation        <<- tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "YELT interpolation type")]
        
        # Get back variable from Input parameter file for YELT Step (supplementation part)
        old_Run_supplementation <<- tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Run supplementation")]
        old_mf_correlation      <<- as.double(tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Correlation between miss factors")])
        

        old_corr_prop_oth       <<- as.double(tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Correlation between property and non-property for supplementation")])
        old_Input.format        <<- tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Input format supplementation")]
        
        # Result template construction - mean, VaR, STEC
        ## MJ: modif AoC per LoB
        results_aoc           <<- data.frame(matrix(ncol = 14, nrow = 9))
        colnames(results_aoc) <<- c("STEC_LoB", "step0", "step0bis", "step1.1", "step1.2", "step1.3", "step1.4", "step2", "step3", "step4", "step5", "step6", "step7", "step8")
        rownames(results_aoc) <<- c("mean prop", "mean supp", "mean tot", "VaR prop", "VaR supp", "VaR tot", "STEC prop", "STEC supp", "STEC tot")
        
        # Result template construction - NIVs
        ## MJ: modif AoC per LoB
        results_niv           <<- data.frame(matrix(ncol = 14, nrow = 2))
        colnames(results_niv) <<- c("STEC_LoB", "step0", "step0bis", "step1.1", "step1.2", "step1.3", "step1.4", "step2", "step3", "step4", "step5", "step6", "step7", "step8")
        rownames(results_niv) <<- c("NIV Portfolio", "NIV Maps")
        results_niv$STEC_LoB  <<- "All"

        # Usefull variable for NIVs FY N-1 calculus 
        DR_cap                     <<- old_DR_cap
        TNT_sim_resolution         <<- old_TNT_sim_resolution
        sto_location_trials        <<- old_sto_location_trials
        industrial_site_range      <<- old_industrial_site_range
        industrial_site_resolution <<- old_industrial_site_resolution
        
        # Completion of results template with FY N-1 values
        results_template     <<- list.files(path=AOC_folder, pattern="Results_template", full.names=TRUE)
        tmp_aoc_results      <<- read.xlsx(xlsxFile = results_template, sheet = 2, rows = c(2, 5, 6), cols = c(11, 12, 13), colNames = FALSE)
        results_aoc$step0    <<- c(tmp_aoc_results$X1[1], tmp_aoc_results$X2[1], tmp_aoc_results$X3[1], tmp_aoc_results$X1[2], tmp_aoc_results$X2[2], tmp_aoc_results$X3[2], tmp_aoc_results$X1[3], tmp_aoc_results$X2[3], tmp_aoc_results$X3[3])
        results_aoc$step0bis <- NA
        
        col_aoc <<- 2 
        
      }
      
      # Source which compute the NIVs (Portoflio and Maps) for FY N-1. We only compute this if ELT1x == "No". If "Yes", you already have the NIV.csv file 
      if((ELT==TRUE & AOC == "Yes" & ELT1x == "No")){
        showModal(modalDialog(
          
          # For AOC : Change in message for NIV computation
          title     = "NIV N-1 computations",
          easyClose = F,
          footer    = NULL
        ))
        
        source(paste0(app_dir,"/start/0 - niv_aoc_last_year.R"))
        
        showModal(modalDialog(
          
          # For AOC : Change in message for NIV computation
          title     = "End of NIV N-1 computations",
          easyClose = T,
          footer    = NULL
        ))
        
      }
      
      #Inizialtion some variable
      
      #0 --> Import, -1 --> ELT, -2 --> YELT
      expo_pretreatment <<- ifelse(Import,0,ifelse(ELT,-1,-2)) 
      
      Clymene_referential <<-""
      
      if(Clymene_referential == ""){
        Clymene_referential  <<- paste0(app_dir,"/www/CLYMENE_REFERENCE_TABLES.xlsx")
        internal_referential <<-"Internal referential"
      }else{ 
        dir.create(paste0(global_output,"/Inputs/"),showWarnings=FALSE,recursive=TRUE)
        file.copy(from=Clymene_referential,to=paste0(global_output,"/Inputs/",basename(Clymene_referential)),recursive=FALSE)
        internal_referential <<- basename(Clymene_referential)
      }
      
      if(!exists("Clymene_referential"))
      {
        Clymene_referential <<- input$start_local_mode_ref$datapath
      }
      
      Notus_Cube <<- input$file_Notus_Cube$datapath
      
      Conflagration_mode <<- (peril_type=="CF")
      
      if(!(exists("Input_parameters"))){
        # For AOC : Input_parameters initialization 
        Input_parameters <<- list(PARAMETER=c("Entity name", "Peril", "Catfile size", "Currency", "Exposure mode", "Clymene referential", "Conflagration peril", 
                                              "Property structure total DR threshold", "Square map resolution", "Industrial site surface", "Industrial site resolution", 
                                              "Number of threads", "Job size", "ELT tonnage resolution", "Lower hazard severity threshold", "PGF", "PEA", "DQR", "Total adjustment",
                                              "YELT full size", "Enable weights", "Loss materiality threshold", "Run supplementation", "Correlation between miss factors", "Number of YELT programs", 
                                              "YELT interpolation type", "Correlation between property and non-property for supplementation", "Input format supplementation"),
                                  VALUE=c(entity_name, peril_type, catfile_target_size, local_currency, expo_pretreatment, internal_referential, "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", ""))
        
      }
      
      if(AOC == 'Yes'){
        
        if(!exists("old_Input_parameters")){
          # For AOC : old Input_parameters initialization
          old_Input_parameters <<- list(PARAMETER=c("Entity name", "Peril", "Catfile size", "Currency", "Exposure mode", "Clymene referential", "Conflagration peril", 
                                                    "Property structure total DR threshold", "Square map resolution", "Industrial site surface", "Industrial site resolution", 
                                                    "Number of threads", "Job size", "ELT tonnage resolution", "Lower hazard severity threshold", "PGF", "PEA", "DQR", "Total adjustment",
                                                    "YELT full size", "Enable weights", "Loss materiality threshold", "Run supplementation", "Correlation between miss factors", "Number of YELT programs", 
                                                    "YELT interpolation type", "Correlation between property and non-property for supplementation", "Input format supplementation"),
                                        VALUE=c(entity_name, peril_type, catfile_target_size, local_currency, expo_pretreatment, internal_referential, tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Conflagration peril")],
                                                tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Property structure total DR threshold")], tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Square map resolution")], tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Industrial site surface")], tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Industrial site resolution")], 
                                                tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Number of threads")], tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Job size")], tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "ELT tonnage resolution")], tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Lower hazard severity threshold")], tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "PGF")], tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "PEA")], tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "DQR")], tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Total adjustment")],
                                                tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "YELT full size")], tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Enable weights")], tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Loss materiality threshold")], tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Run supplementation")], tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Correlation between miss factors")], tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Number of YELT programs")], 
                                                tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "YELT interpolation type")], tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Correlation between property and non-property for supplementation")], tmp_aoc$VALUE[which(tmp_aoc$PARAMETER == "Input format supplementation")]))
          
          Input_parameters_0 <<- old_Input_parameters
          
          # For AOC : Input_parameters step by step initialization
          old_Input_parameters <<- list(PARAMETER=c("Entity name", "Peril", "Catfile size", "Currency", "Exposure mode", "Clymene referential", "Conflagration peril", 
                                                    "Property structure total DR threshold", "Square map resolution", "Industrial site surface", "Industrial site resolution", 
                                                    "Number of threads", "Job size", "ELT tonnage resolution", "Lower hazard severity threshold", "PGF", "PEA", "DQR", "Total adjustment",
                                                    "YELT full size", "Enable weights", "Loss materiality threshold", "Run supplementation", "Correlation between miss factors", "Number of YELT programs", 
                                                    "YELT interpolation type", "Correlation between property and non-property for supplementation", "Input format supplementation"),
                                        VALUE=c(entity_name, peril_type, catfile_target_size, local_currency, expo_pretreatment, internal_referential, "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", ""))
          
          Input_parameters_1.1 <<- old_Input_parameters
          Input_parameters_1.2 <<- old_Input_parameters
          Input_parameters_1.3 <<- old_Input_parameters
          Input_parameters_1.4 <<- old_Input_parameters
          Input_parameters_2   <<- old_Input_parameters
          Input_parameters_3   <<- old_Input_parameters
          Input_parameters_4   <<- old_Input_parameters
          Input_parameters_5   <<- old_Input_parameters
          Input_parameters_6   <<- old_Input_parameters
          Input_parameters_7   <<- old_Input_parameters
          
          rm(tmp_aoc, results_template)
          gc()
        }
      }

      if(Import)
      {
        showTab(inputId = "nav_tab", target = "tab_icd")
        updateTabsetPanel(session, "nav_tab",selected = "tab_icd")
      }
      
      if(ELT)
      {
        showTab(inputId = "nav_tab", target = "tab_elt")
        if(!Import)
        {
          updateTabsetPanel(session, "nav_tab", selected = "tab_elt")
        }
      }
      
      if(YELT)
      {
        showTab(inputId = "nav_tab", target = "tab_yelt")
        if(!(Import & ELT))
        {
          updateTabsetPanel(session, "nav_tab", selected = "tab_yelt")
        }
      }
      
      if(data_visu)
      {
        showTab(inputId = "nav_tab", target = "tab_data_visu")
        updateTabsetPanel(session, "nav_tab", selected = "tab_data_visu")
      }
      
      
    }else{
      showModal(modalDialog(
        
        # For AOC : Change in message to add AoC unavailable run
        title     = "Error of selection","If import and YELT are selected, then ELT must also be selected or both import and YELT must be run separatly. And, if you select AoC, you must fill the FY N-1 folder path and you must have ELT outputs before running the YELT Step.",
        easyClose = T,
        footer    = NULL
      ))
    }
  })

  #ICD Button
  observeEvent(input$icd_button, {
    showModal(modalDialog(
      title     = "Processing Clymene data",
      easyClose = F,
      footer    = NULL
    ))
    
    temps_debut <<- Sys.time()
    
    #UUID_output <- UUIDgenerate(use.time = TRUE, n = 1L, output = c("string", "raw", "uuid"))
    #dir.create(paste(input$house_output_global,UUID_output,sep= "/"))
    #global_output <<- input$house_output_global
    
    global_output <<- paste(input$house_output_global,UUID_output,sep= "/")
    Import        <<- input$start_check_import
    ELT           <<- input$start_check_elt
    YELT          <<- input$start_check_yelt
    
    Conflagration_peril   <<- input$icd_conflag_peril
    
    if(Conflagration_peril == "Gaz leak"){
      Conflagration_peril <<- 1
    }else {
      Conflagration_peril <<- 2
    }
  
    
    #Get back variable from GUI START
    peril <<- input$icd_iso2_clymene
    
    import_data_path <<- paste0(normalizePath(input$icd_expo_folder,"/"),"/")
    site_file_split  <<- as.integer(input$icd_site_file)
    
    if(peril_type == "CF")
    { 
      extraction_ind_sites <<- as.double(input$icd_extraction_is)
    }
    
    elt_data_path  <<- import_data_path
    expo_data_path <<- ifelse(Import,import_data_path,elt_data_path)

    rm(import_data_path,elt_data_path)
    
    ##Revert
    source(paste0(app_dir,"/icd/1 - load_exposure_data_1.R"))
    
    output$Path_fill_segment_and_STEC_LoB_mapping <- renderText( paste(expo_data_path,"/Segment_and_STEC_LoBs_mapping/",sep=""))
    
    if(load_exposure_data_complete){
      showTab(inputId = "nav_tab", target = "tab_fill_mapping")
      updateTabsetPanel(session, "nav_tab",selected = "tab_fill_mapping")
    }

    temps_fin <<- Sys.time()
    runtime   <- (as.numeric(temps_fin) - as.numeric(temps_debut))
    
    if (runtime < 60) {
      duration <<- paste('Run Time:', round(runtime, 2), 'secs')
    }else{
      duration <<- paste('Run Time:', round(runtime / 60, 2), 'min')
    }
    
    showModal(modalDialog(
      title     = "Clymene data processed. Please update the files in the below path and generate RData",
      duration,
      easyClose = T,
      footer    = NULL
    )) 

    observeEvent(input$load_mapped_data_button, {
      showModal(modalDialog(
        title     = "Generating RData",
        easyClose = F,
        footer    = NULL
      ))
  
      source(paste0(app_dir,"/icd/1 - load_mapped_data.R"))  
    
      if(exposure_mapping_complete){
        showModal(modalDialog(
          title     = "Step 1 : Clymene data import is completed. RData needed for step 2 is available",
          easyClose = T,
          footer    = NULL
        ))
      }
    })
  })

  #ELT Button
  observeEvent(input$elt_button, {
    showModal(modalDialog(
      title     = "Step 2 : Processing ELT",
      easyClose = F,
      footer    = NULL
    ))
    
    temps_debut <<- Sys.time()
    
    #global_output <<- input$house_output_global
    
    global_output <<- paste(input$house_output_global,UUID_output,sep= "/")
    Import        <<- input$start_check_import
    ELT           <<- input$start_check_elt
    YELT          <<- input$start_check_yelt
    
    # For AOC : Copy/paste the Clymene referential initialization so as not to overwrite it during the various runs
    Clymene_referential <<- ""
    
    if(Clymene_referential == ""){
      Clymene_referential  <<- paste0(app_dir,"/www/CLYMENE_REFERENCE_TABLES.xlsx")
      internal_referential <<- "Internal referential"
    }else{
      dir.create(paste0(global_output,"/Inputs/"),showWarnings=FALSE,recursive=TRUE)
      file.copy(from=Clymene_referential,to=paste0(global_output,"/Inputs/",basename(Clymene_referential)),recursive=FALSE)
      internal_referential<<-basename(Clymene_referential)
    }
    
    if(!exists("Clymene_referential"))
    {
      Clymene_referential<<- input$start_local_mode_ref$datapath
    }
    
    # For AOC : Variable for saving the path of the Clymene referential 
    tmp_clymene_referential <<- Clymene_referential
    
    # For AOC : Get back variable from GUI Start (Boolean for AoC Run and for ELT Step AoC folder)
    AOC   <<- input$aoc_check
    ELT1x <<- input$aoc_1x_check
  
    #Get back variable from GUI START
    
    # For AOC : Get back FY N variables for the ELT Step
    new_geog_area           <<- input$elt_area
    new_DR_cap              <<- as.double(input$elt_dr_treshold)
    new_sto_location_trials <<- as.double(input$elt_area_grid)
    multicore_option        <<- as.double(input$elt_multithread)
    chunk1                  <<- as.double(input$elt_eachthread)
    new_TNT_sim_resolution  <<- input$elt_number_tonnage
    
    if(new_TNT_sim_resolution!="as FY20" & new_TNT_sim_resolution!="Unknown")
    {
      new_TNT_sim_resolution <<- as.integer(new_TNT_sim_resolution)
    }
    
    # For AOC : Get back FY N variables 
    if(peril_type == "TE")
    {
      # only if modelling industrial conflagration
      new_industrial_site_range      <<- 200
      new_industrial_site_resolution <<- 40
    }else{
      new_industrial_site_range      <<- as.double(input$elt_indus_surface)
      new_industrial_site_resolution <<- as.double(input$elt_indus_grid)
      Conflagration_peril            <<- input$elt_conflag_peril
      
      if(Conflagration_peril == "Gaz leak"){
        Conflagration_peril <<- 1
      }else {
        Conflagration_peril <<- 2
      }
    }

    elt_data_path <- input$elt_mapped_expo
    
    if(!exists("import_data_path"))
    {
      import_data_path <<- NULL
    }
    
    expo_data_path <<- ifelse(Import,import_data_path,elt_data_path)
    
    # For AOC : saving current inputs in the Inputs_parameters tab
    Input_parameters$VALUE[7]  <<- ifelse(peril_type == "TE", "", Conflagration_peril)
    Input_parameters$VALUE[8]  <<- new_DR_cap
    Input_parameters$VALUE[9]  <<- new_sto_location_trials
    Input_parameters$VALUE[10] <<- new_industrial_site_range
    Input_parameters$VALUE[11] <<- new_industrial_site_resolution
    Input_parameters$VALUE[12] <<- multicore_option
    Input_parameters$VALUE[13] <<- chunk1
    Input_parameters$VALUE[14] <<- new_TNT_sim_resolution
    
    # For AOC : for AoC, in ELT step, we optimize the number of runs. We create boolean wariables which represent the change in parameters
    if(AOC == "Yes"){      
      
      # For AOC : boolean creation
      bool_DR_cap                     <<- (old_DR_cap == new_DR_cap)
      bool_TNT_sim_resolution         <<- (old_TNT_sim_resolution == new_TNT_sim_resolution)
      bool_sto_location_trials        <<- (old_sto_location_trials == new_sto_location_trials)
      bool_industrial_site_range      <<- (old_industrial_site_range == new_industrial_site_range)
      bool_industrial_site_resolution <<- (old_industrial_site_resolution == new_industrial_site_resolution)
      
      step_1.1 <<- ifelse(peril_type=="TE",ifelse((bool_DR_cap & bool_TNT_sim_resolution & bool_sto_location_trials), 1, 0),ifelse((bool_DR_cap & bool_TNT_sim_resolution & bool_sto_location_trials & bool_industrial_site_range & bool_industrial_site_resolution), 1, 0))
      step_1.2 <<- ifelse(!(bool_DR_cap), 1, 0)
      step_1.3 <<- ifelse(!(bool_TNT_sim_resolution), 1, 0)
      step_1.4 <<- ifelse(peril_type=="TE",ifelse((bool_DR_cap & bool_TNT_sim_resolution & bool_sto_location_trials), 1, 0),ifelse((bool_DR_cap & bool_TNT_sim_resolution & bool_sto_location_trials & bool_industrial_site_range & bool_industrial_site_resolution), 1, 0))
      
      # For AOC : path which contain old areas
      old_geog_area <<- paste0(AOC_folder, "/old_areas")
      
      # For AOC : if Step 1.1 = 1, then all parameters are equal between the two exercises. We have to run just 1 time the ELT Step for old and new areas
      if(step_1.1 == 1) {
        
        DR_cap                     <<- new_DR_cap
        TNT_sim_resolution         <<- new_TNT_sim_resolution
        sto_location_trials        <<- new_sto_location_trials
        industrial_site_range      <<- new_industrial_site_range
        industrial_site_resolution <<- new_industrial_site_resolution
        
        new_geog_area <<- new_geog_area
        old_geog_area <<- old_geog_area
        
        # For AOC : saving current inputs in the Inputs_parameters tab
        Input_parameters_1.1$VALUE[7]  <<- ifelse(peril_type == "TE", "", Conflagration_peril)
        Input_parameters_1.1$VALUE[8]  <<- DR_cap
        Input_parameters_1.1$VALUE[9]  <<- sto_location_trials
        Input_parameters_1.1$VALUE[10] <<- industrial_site_range
        Input_parameters_1.1$VALUE[11] <<- industrial_site_resolution
        Input_parameters_1.1$VALUE[12] <<- multicore_option
        Input_parameters_1.1$VALUE[13] <<- chunk1
        Input_parameters_1.1$VALUE[14] <<- TNT_sim_resolution
        
        print("apply retreatment code")
        
        id_run <<- "1.1 and Central"
        
        print(paste0("Starting ELT for Step ", id_run))
        
        source(paste0(app_dir,"/start/0 - functions_vulnerability.R"))
        source(paste0(app_dir,"/elt/2 - retreatement_elt_first.R"))
        source(paste0(app_dir,"/elt/2 - advance_inputs.R"))
        
        showModal(modalDialog(
          title     = "Processing Vulnerability for Step 1.1 and Central",
          easyClose = F,
          footer    = NULL
        ))
        
        withProgress(message = 'Processing Vulnerability', value = 0, {
          # Number of times we'll go through the loop
          n <- 1
          
          for (i in 1:n){
            source(paste0(app_dir,"/elt/2 - vulnerability_property.R"))
            incProgress(1/n, detail = paste("Processing", i))
            # Pause for 0.1 seconds to simulate a long computation.
            Sys.sleep(0.1)
          }
        })
        
        # For AOC : Copy/Paste the Step 1.1 results for the steps 1.2 to 1.4 and saving the outputs
        {
          path_elt  <- paste0("/ELT/ELT_1.2")
          path_area <- paste0(global_output,path_elt)
          
          dir.create(path_area,showWarnings=FALSE,recursive=TRUE)
          file.copy(from=paste0(global_output,"/ELT/ELT_1.1/", list.files(paste0(global_output,"/ELT/ELT_1.1/"))),to=path_area, recursive = TRUE)
          
          Input_parameters_1.2$VALUE[7]  <<- Input_parameters_1.1$VALUE[7]
          Input_parameters_1.2$VALUE[8]  <<- Input_parameters_1.1$VALUE[8]
          Input_parameters_1.2$VALUE[9]  <<- Input_parameters_1.1$VALUE[9] 
          Input_parameters_1.2$VALUE[10] <<- Input_parameters_1.1$VALUE[10]
          Input_parameters_1.2$VALUE[11] <<- Input_parameters_1.1$VALUE[11]
          Input_parameters_1.2$VALUE[12] <<- Input_parameters_1.1$VALUE[12]
          Input_parameters_1.2$VALUE[13] <<- Input_parameters_1.1$VALUE[13]
          Input_parameters_1.2$VALUE[14] <<- Input_parameters_1.1$VALUE[14]
          
          path_elt  <- paste0("/ELT/ELT_1.3")
          path_area <- paste0(global_output,path_elt)
          
          dir.create(path_area,showWarnings=FALSE,recursive=TRUE)
          file.copy(from=paste0(global_output,"/ELT/ELT_1.1/", list.files(paste0(global_output,"/ELT/ELT_1.1/"))),to=path_area, recursive = TRUE)
          
          Input_parameters_1.3$VALUE[7]  <<- Input_parameters_1.1$VALUE[7]
          Input_parameters_1.3$VALUE[8]  <<- Input_parameters_1.1$VALUE[8]
          Input_parameters_1.3$VALUE[9]  <<- Input_parameters_1.1$VALUE[9] 
          Input_parameters_1.3$VALUE[10] <<- Input_parameters_1.1$VALUE[10]
          Input_parameters_1.3$VALUE[11] <<- Input_parameters_1.1$VALUE[11]
          Input_parameters_1.3$VALUE[12] <<- Input_parameters_1.1$VALUE[12]
          Input_parameters_1.3$VALUE[13] <<- Input_parameters_1.1$VALUE[13]
          Input_parameters_1.3$VALUE[14] <<- Input_parameters_1.1$VALUE[14]
          
          path_elt  <- paste0("/ELT/ELT_1.4")
          path_area <- paste0(global_output,path_elt)
          
          dir.create(path_area,showWarnings=FALSE,recursive=TRUE)
          file.copy(from=paste0(global_output,"/ELT/ELT_1.1/", list.files(paste0(global_output,"/ELT/ELT_1.1/"))),to=path_area, recursive = TRUE)
          
          Input_parameters_1.4$VALUE[7]  <<- Input_parameters_1.1$VALUE[7]
          Input_parameters_1.4$VALUE[8]  <<- Input_parameters_1.1$VALUE[8]
          Input_parameters_1.4$VALUE[9]  <<- Input_parameters_1.1$VALUE[9] 
          Input_parameters_1.4$VALUE[10] <<- Input_parameters_1.1$VALUE[10]
          Input_parameters_1.4$VALUE[11] <<- Input_parameters_1.1$VALUE[11]
          Input_parameters_1.4$VALUE[12] <<- Input_parameters_1.1$VALUE[12]
          Input_parameters_1.4$VALUE[13] <<- Input_parameters_1.1$VALUE[13]
          Input_parameters_1.4$VALUE[14] <<- Input_parameters_1.1$VALUE[14]
          
          Input_parameters_2 <<- Input_parameters_1.4
          Input_parameters_3 <<- Input_parameters_1.4
          Input_parameters_4 <<- Input_parameters_1.4
          Input_parameters_5 <<- Input_parameters_1.4
          Input_parameters_6 <<- Input_parameters_1.4
          Input_parameters_7 <<- Input_parameters_1.4
          
          
          # For AoC : for those steps, we keep the NIVs from step 1.1 
          results_niv$step1.2 <<- results_niv$step1.1
          results_niv$step1.3 <<- results_niv$step1.1
          results_niv$step1.4 <<- results_niv$step1.1
          
          # For AoC : NIV export and finish the ELT
          fwrite(results_niv, paste0(AOC_folder, "/NIV.csv"),row.names = T, col.names = T)
        }
        
        temps_fin <<- Sys.time()
        runtime   <-  (as.numeric(temps_fin) - as.numeric(temps_debut))
        
        if (runtime < 60) {
          duration <<- paste('Run Time:', round(runtime, 2), 'secs')
        }else{
          duration <<- paste('Run Time:', round(runtime / 60, 2), 'min')
        }
        
      }else{
        
        # For AOC : if Step 1.1 = 0, then it exist parameters non equal between the two exercises. We have to run the ELT Step separetely 
        DR_cap                     <<- old_DR_cap
        TNT_sim_resolution         <<- old_TNT_sim_resolution
        sto_location_trials        <<- old_sto_location_trials
        industrial_site_range      <<- old_industrial_site_range
        industrial_site_resolution <<- old_industrial_site_resolution
        geog_area                  <<- old_geog_area
        
        Input_parameters_1.1$VALUE[7]  <<- ifelse(peril_type == "TE", "", Conflagration_peril)
        Input_parameters_1.1$VALUE[8]  <<- DR_cap
        Input_parameters_1.1$VALUE[9]  <<- sto_location_trials
        Input_parameters_1.1$VALUE[10] <<- industrial_site_range
        Input_parameters_1.1$VALUE[11] <<- industrial_site_resolution
        Input_parameters_1.1$VALUE[12] <<- multicore_option
        Input_parameters_1.1$VALUE[13] <<- chunk1
        Input_parameters_1.1$VALUE[14] <<- TNT_sim_resolution
        
        print("apply retreatment code")
        
        id_run <<- "1.1"
        
        print(paste0("Starting ELT for Step ", id_run))
        
        source(paste0(app_dir,"/start/0 - functions_vulnerability.R"))
        source(paste0(app_dir,"/elt/2 - retreatement_elt_first.R"))
        source(paste0(app_dir,"/elt/2 - advance_inputs.R"))
        
        showModal(modalDialog(
          title     = "Processing Vulnerability for Step 1.1",
          easyClose = F,
          footer    = NULL
        ))
        
        withProgress(message = 'Processing Vulnerability', value = 0, {
          # Number of times we'll go through the loop
          n <- 1
          
          for (i in 1:n) {
            source(paste0(app_dir,"/elt/2 - vulnerability_property.R"))
            incProgress(1/n, detail = paste("Processing", i))
            # Pause for 0.1 seconds to simulate a long computation.
            Sys.sleep(0.1)
          }
        })
        
        temps_fin <<- Sys.time()
        runtime   <-  (as.numeric(temps_fin) - as.numeric(temps_debut))
        
        if (runtime < 60) {
          duration <<- paste('Run Time:', round(runtime, 2), 'secs')
        }else{
          duration <<- paste('Run Time:', round(runtime / 60, 2), 'min')
        }
        
        if(step_1.2 == 1)
        {
          DR_cap                     <<- new_DR_cap
          TNT_sim_resolution         <<- old_TNT_sim_resolution
          sto_location_trials        <<- old_sto_location_trials
          industrial_site_range      <<- old_industrial_site_range
          industrial_site_resolution <<- old_industrial_site_resolution
          geog_area                  <<- old_geog_area
          
          Input_parameters_1.2$VALUE[7]  <<- ifelse(peril_type == "TE", "", Conflagration_peril)
          Input_parameters_1.2$VALUE[8]  <<- DR_cap
          Input_parameters_1.2$VALUE[9]  <<- sto_location_trials
          Input_parameters_1.2$VALUE[10] <<- industrial_site_range
          Input_parameters_1.2$VALUE[11] <<- industrial_site_resolution
          Input_parameters_1.2$VALUE[12] <<- multicore_option
          Input_parameters_1.2$VALUE[13] <<- chunk1
          Input_parameters_1.2$VALUE[14] <<- TNT_sim_resolution
          
          print("apply retreatment code")
          
          id_run <<- "1.2"
          
          print(paste0("Starting ELT for Step ", id_run))
          
          source(paste0(app_dir,"/start/0 - functions_vulnerability.R"))
          source(paste0(app_dir,"/elt/2 - retreatement_elt_first.R"))
          source(paste0(app_dir,"/elt/2 - advance_inputs.R"))
          
          showModal(modalDialog(
            title     = "Processing Vulnerability for Step 1.2",
            easyClose = F,
            footer    = NULL
          ))
          
          withProgress(message = 'Processing Vulnerability', value = 0, {
            # Number of times we'll go through the loop
            n <- 1
            
            for (i in 1:n) {
              source(paste0(app_dir,"/elt/2 - vulnerability_property.R"))
              incProgress(1/n, detail = paste("Processing", i))
              # Pause for 0.1 seconds to simulate a long computation.
              Sys.sleep(0.1)
            }
          })
          
          temps_fin <<- Sys.time()
          runtime <- (as.numeric(temps_fin) - as.numeric(temps_debut))
          
          if (runtime < 60) {
            duration <<- paste('Run Time:', round(runtime, 2), 'secs')
          } else {
            duration <<- paste('Run Time:', round(runtime / 60, 2), 'min')
          }
          
        }else{
          
          # For AOC : Copy/Paste the Step 1.1 results for the steps 1.2 when DR thresold is the same between the two exercises
          {
            path_elt  <- paste0("/ELT/ELT_1.2")
            path_area <- paste0(global_output,path_elt)
            
            dir.create(path_area,showWarnings=FALSE,recursive=TRUE)
            file.copy(from=paste0(global_output,"/ELT/ELT_1.1/", list.files(paste0(global_output,"/ELT/ELT_1.1/"))),to=path_area, recursive = TRUE)
            
            Input_parameters_1.2$VALUE[7]  <<- Input_parameters_1.1$VALUE[7]
            Input_parameters_1.2$VALUE[8]  <<- Input_parameters_1.1$VALUE[8]
            Input_parameters_1.2$VALUE[9]  <<- Input_parameters_1.1$VALUE[9] 
            Input_parameters_1.2$VALUE[10] <<- Input_parameters_1.1$VALUE[10]
            Input_parameters_1.2$VALUE[11] <<- Input_parameters_1.1$VALUE[11]
            Input_parameters_1.2$VALUE[12] <<- Input_parameters_1.1$VALUE[12]
            Input_parameters_1.2$VALUE[13] <<- Input_parameters_1.1$VALUE[13]
            Input_parameters_1.2$VALUE[14] <<- Input_parameters_1.1$VALUE[14]
            
            results_niv$step1.2 <<- results_niv$step1.1
          }
        }
        
        if(step_1.3 == 1)
        {
          DR_cap                     <<- new_DR_cap
          TNT_sim_resolution         <<- new_TNT_sim_resolution
          sto_location_trials        <<- old_sto_location_trials
          industrial_site_range      <<- old_industrial_site_range
          industrial_site_resolution <<- old_industrial_site_resolution
          geog_area                  <<- old_geog_area
          
          Input_parameters_1.3$VALUE[7]  <<- ifelse(peril_type == "TE", "", Conflagration_peril)
          Input_parameters_1.3$VALUE[8]  <<- DR_cap
          Input_parameters_1.3$VALUE[9]  <<- sto_location_trials
          Input_parameters_1.3$VALUE[10] <<- industrial_site_range
          Input_parameters_1.3$VALUE[11] <<- industrial_site_resolution
          Input_parameters_1.3$VALUE[12] <<- multicore_option
          Input_parameters_1.3$VALUE[13] <<- chunk1
          Input_parameters_1.3$VALUE[14] <<- TNT_sim_resolution
          
          print("apply retreatment code")
          
          id_run <<- "1.3"
          
          print(paste0("Starting ELT for Step ", id_run))
          
          source(paste0(app_dir,"/start/0 - functions_vulnerability.R"))
          source(paste0(app_dir,"/elt/2 - retreatement_elt_first.R"))
          source(paste0(app_dir,"/elt/2 - advance_inputs.R"))
          
          showModal(modalDialog(
            title     = "Processing Vulnerability for Step 1.3",
            easyClose = F,
            footer    = NULL
          ))
          
          withProgress(message = 'Processing Vulnerability', value = 0, {
            # Number of times we'll go through the loop
            n <- 1
            
            for (i in 1:n) {
              source(paste0(app_dir,"/elt/2 - vulnerability_property.R"))
              incProgress(1/n, detail = paste("Processing", i))
              # Pause for 0.1 seconds to simulate a long computation.
              Sys.sleep(0.1)
            }
          })
          
          temps_fin <<- Sys.time()
          runtime   <-  (as.numeric(temps_fin) - as.numeric(temps_debut))
          
          if (runtime < 60) {
            duration <<- paste('Run Time:', round(runtime, 2), 'secs')
          } else {
            duration <<- paste('Run Time:', round(runtime / 60, 2), 'min')
          }
          
        }else{
          
          if (step_1.2 == 1){
            
            # For AOC : Copy/Paste the Step 1.2 results for the steps 1.3 if DR Thresold has changed
            {
              path_elt  <- paste0("/ELT/ELT_1.3")
              path_area <- paste0(global_output,path_elt)
              
              dir.create(path_area,showWarnings=FALSE,recursive=TRUE)
              file.copy(from=paste0(global_output,"/ELT/ELT_1.2/", list.files(paste0(global_output,"/ELT/ELT_1.2/"))),to=path_area, recursive = TRUE)
              
              Input_parameters_1.3$VALUE[7]  <<- Input_parameters_1.2$VALUE[7]
              Input_parameters_1.3$VALUE[8]  <<- Input_parameters_1.2$VALUE[8]
              Input_parameters_1.3$VALUE[9]  <<- Input_parameters_1.2$VALUE[9] 
              Input_parameters_1.3$VALUE[10] <<- Input_parameters_1.2$VALUE[10]
              Input_parameters_1.3$VALUE[11] <<- Input_parameters_1.2$VALUE[11]
              Input_parameters_1.3$VALUE[12] <<- Input_parameters_1.2$VALUE[12]
              Input_parameters_1.3$VALUE[13] <<- Input_parameters_1.2$VALUE[13]
              Input_parameters_1.3$VALUE[14] <<- Input_parameters_1.2$VALUE[14]
              
              results_niv$step1.3 <<- results_niv$step1.2
            }
            
          }else{
            
            # For AOC : Copy/Paste the Step 1.1 results for the steps 1.3 if no change in DR threshold
            {
              path_elt  <- paste0("/ELT/ELT_1.3")
              path_area <- paste0(global_output,path_elt)
              
              dir.create(path_area,showWarnings=FALSE,recursive=TRUE)
              file.copy(from=paste0(global_output,"/ELT/ELT_1.1/", list.files(paste0(global_output,"/ELT/ELT_1.1/"))),to=path_area, recursive = TRUE)
              
              Input_parameters_1.3$VALUE[7]  <<- Input_parameters_1.1$VALUE[7]
              Input_parameters_1.3$VALUE[8]  <<- Input_parameters_1.1$VALUE[8]
              Input_parameters_1.3$VALUE[9]  <<- Input_parameters_1.1$VALUE[9] 
              Input_parameters_1.3$VALUE[10] <<- Input_parameters_1.1$VALUE[10]
              Input_parameters_1.3$VALUE[11] <<- Input_parameters_1.1$VALUE[11]
              Input_parameters_1.3$VALUE[12] <<- Input_parameters_1.1$VALUE[12]
              Input_parameters_1.3$VALUE[13] <<- Input_parameters_1.1$VALUE[13]
              Input_parameters_1.3$VALUE[14] <<- Input_parameters_1.1$VALUE[14]
              
              results_niv$step1.3 <<- results_niv$step1.1
              
            }
          }
        }
        
        if(step_1.4 == 0)
        {
          DR_cap                     <<- new_DR_cap
          TNT_sim_resolution         <<- new_TNT_sim_resolution
          sto_location_trials        <<- new_sto_location_trials
          industrial_site_range      <<- new_industrial_site_range
          industrial_site_resolution <<- new_industrial_site_resolution
          new_geog_area              <<- new_geog_area
          old_geog_area              <<- old_geog_area
          
          Input_parameters_1.4$VALUE[7]  <<- ifelse(peril_type == "TE", "", Conflagration_peril)
          Input_parameters_1.4$VALUE[8]  <<- DR_cap
          Input_parameters_1.4$VALUE[9]  <<- sto_location_trials
          Input_parameters_1.4$VALUE[10] <<- industrial_site_range
          Input_parameters_1.4$VALUE[11] <<- industrial_site_resolution
          Input_parameters_1.4$VALUE[12] <<- multicore_option
          Input_parameters_1.4$VALUE[13] <<- chunk1
          Input_parameters_1.4$VALUE[14] <<- TNT_sim_resolution
          
          Input_parameters_2 <<- Input_parameters_1.4
          Input_parameters_3 <<- Input_parameters_1.4
          Input_parameters_4 <<- Input_parameters_1.4
          Input_parameters_5 <<- Input_parameters_1.4
          Input_parameters_6 <<- Input_parameters_1.4
          Input_parameters_7 <<- Input_parameters_1.4
          
          print("apply retreatment code")
          
          id_run <<- "1.4 and Central"
          
          print(paste0("Starting ELT for Step ", id_run))
          
          source(paste0(app_dir,"/start/0 - functions_vulnerability.R"))
          source(paste0(app_dir,"/elt/2 - retreatement_elt_first.R"))
          source(paste0(app_dir,"/elt/2 - advance_inputs.R"))
          
          showModal(modalDialog(
            title     = "Processing Vulnerability for Step 1.4 and Central",
            easyClose = F,
            footer    = NULL
          ))
          
          withProgress(message = 'Processing Vulnerability', value = 0, {
            # Number of times we'll go through the loop
            n <- 1
            
            for (i in 1:n) {
              source(paste0(app_dir,"/elt/2 - vulnerability_property.R"))
              incProgress(1/n, detail = paste("Processing", i))
              # Pause for 0.1 seconds to simulate a long computation.
              Sys.sleep(0.1)
            }
          })
          
          # For AoC : NIV export and finish the ELT
          fwrite(results_niv, paste0(AOC_folder, "/NIV.csv"),row.names = T, col.names = T)
          
          temps_fin <<- Sys.time()
          runtime <- (as.numeric(temps_fin) - as.numeric(temps_debut))
          
          if (runtime < 60) {
            duration <<- paste('Run Time:', round(runtime, 2), 'secs')
          } else {
            duration <<- paste('Run Time:', round(runtime / 60, 2), 'min')
          }
        }
      }
      
    }else{
      
      # For AOC : if we are not in AoC Runs
      
      geog_area                  <<- new_geog_area
      DR_cap                     <<- new_DR_cap
      sto_location_trials        <<- new_sto_location_trials
      TNT_sim_resolution         <<- new_TNT_sim_resolution
      industrial_site_range      <<- new_industrial_site_range
      industrial_site_resolution <<- new_industrial_site_resolution
      
      print("apply retreatment code")
      
      id_run <<- "Central"
      
      print("Starting ELT without AOC")
      
      source(paste0(app_dir,"/start/0 - functions_vulnerability.R"))
      source(paste0(app_dir,"/elt/2 - retreatement_elt_first.R"))
      source(paste0(app_dir,"/elt/2 - advance_inputs.R"))
      
      showModal(modalDialog(
        title     = "Processing Vulnerability",
        easyClose = F,
        footer    = NULL
      ))
      
      withProgress(message = 'Processing Vulnerability', value = 0, {
        # Number of times we'll go through the loop
        n <- 1
        
        for (i in 1:n) {
          source(paste0(app_dir,"/elt/2 - vulnerability_property.R"))
          incProgress(1/n, detail = paste("Processing", i))
          # Pause for 0.1 seconds to simulate a long computation.
          Sys.sleep(0.1)
        }
      })
      
      temps_fin <<- Sys.time()
      runtime <- (as.numeric(temps_fin) - as.numeric(temps_debut))
      
      if (runtime < 60) {
        duration <<- paste('Run Time:', round(runtime, 2), 'secs')
      } else {
        duration <<- paste('Run Time:', round(runtime / 60, 2), 'min')
      }
    }
    
    showModal(modalDialog(
      title     = "ELT done.",
      duration,
      easyClose = T,
      footer    = NULL
    ))
  })
  
  #YELT Button
  observeEvent(input$yelt_button, {
   
    showModal(modalDialog(
      title     = "Step 3 : Processing YELT",
      #easyClose = F,
      easyClose = T,
      footer    = NULL
    ))
    
    #global_output <<- input$house_output_global
    
    global_output <<- paste(input$house_output_global,UUID_output,sep= "/")
    Import        <<- input$start_check_import
    ELT           <<- input$start_check_elt
    YELT          <<- input$start_check_yelt
    
    # For AOC : Get back variable from GUI Start (Boolean for AoC Run and for ELT Step AoC folder)
    AOC   <<- input$aoc_check
    ELT1x <<- input$aoc_1x_check
    
    # For AOC : copy/paste the Clymene referential initialization so as not to overwrite it during the various runs
    Clymene_referential <<- ""
    
    if(Clymene_referential == ""){
      Clymene_referential  <<- paste0(app_dir,"/www/CLYMENE_REFERENCE_TABLES.xlsx")
      internal_referential <<-"Internal referential"
    }else{
      dir.create(paste0(global_output,"/Inputs/"),showWarnings=FALSE,recursive=TRUE)
      file.copy(from=Clymene_referential,to=paste0(global_output,"/Inputs/",basename(Clymene_referential)),recursive=FALSE)
      internal_referential <<- basename(Clymene_referential)
    }
    
    if(!exists("Clymene_referential"))
    {
      Clymene_referential <<- input$start_local_mode_ref$datapath
    }
    
    # For AOC : Variable for saving the path of the Clymene referential 
    tmp_clymene_referential <<- Clymene_referential

    #Get back variable from GUI START
    
    # For AOC : Get back FY N variables for the YELT Step
    new_geog_area                 <<- input$yelt_area
    new_hazard_gen                <<- input$yelt_hazard
    new_elt_data_path             <<- input$yelt_elt
    new_expo_data_path            <<- input$yelt_elt 
    new_TNT_floor                 <<- as.double(input$yelt_severity_floor) 
    new_adj_factor_1              <<- as.double(input$yelt_pgf)
    new_adj_factor_2              <<- as.double(input$yelt_pea)
    new_adj_factor_3              <<- as.double(input$yelt_drq)
    new_DQR_factor                <<- (1+new_adj_factor_1)*(1+new_adj_factor_2)*(1+new_adj_factor_3)
    new_YELT_trial_full_size      <<- as.double(input$yelt_number_trial)
    new_loss_materiality_treshold <<- as.double(input$yelt_simulated_losses)
    new_enable_weights            <<- as.integer(input$yelt_weighting)
    new_YELT_interpolation        <<- input$yelt_interpolation_type
    new_Run_supplementation       <<- input$yelt_loss_supp
    new_mf_correlation            <<- as.double(input$yelt_correl_miss_factors)
    save_YELT_full_size           <<- input$yelt_save_full
    new_start_event_id            <<- as.integer(input$event_id_start)
    
    new_expo_data_path <<- ifelse(Import,import_data_path,new_elt_data_path)
    
    # For AOC : saving the parameters in Inputs_parameters for export
    Input_parameters$VALUE[15] <<- new_TNT_floor
    Input_parameters$VALUE[16] <<- new_adj_factor_1
    Input_parameters$VALUE[17] <<- new_adj_factor_2
    Input_parameters$VALUE[18] <<- new_adj_factor_3
    Input_parameters$VALUE[19] <<- new_DQR_factor
    Input_parameters$VALUE[20] <<- new_YELT_trial_full_size
    Input_parameters$VALUE[21] <<- new_enable_weights
    Input_parameters$VALUE[22] <<- new_loss_materiality_treshold
    Input_parameters$VALUE[23] <<- new_Run_supplementation
    Input_parameters$VALUE[24] <<- new_mf_correlation
    Input_parameters$VALUE[26] <<- new_YELT_interpolation
    
    # For AOC : Start YELT for AOC
    if(AOC == "Yes")
    {
      
      # For AoC : first Step AoC YELT
      {
        id_run <<- "1.1"
        
        col_aoc <<- col_aoc + 1
        
        print(paste0("Start YELT for Step ", id_run))
        
        geog_area                 <<- old_geog_area
        hazard_gen                <<- old_hazard_gen
        elt_data_path             <<- input$elt_1.1_aoc
        expo_data_path            <<- input$elt_1.1_aoc
        TNT_floor                 <<- old_TNT_floor 
        adj_factor_1              <<- old_adj_factor_1
        adj_factor_2              <<- old_adj_factor_2
        adj_factor_3              <<- old_adj_factor_3
        DQR_factor                <<- old_DQR_factor
        YELT_trial_full_size      <<- old_YELT_trial_full_size
        loss_materiality_treshold <<- old_loss_materiality_treshold
        enable_weights            <<- old_enable_weights
        YELT_interpolation        <<- old_YELT_interpolation
        Run_supplementation       <<- old_Run_supplementation
        mf_correlation            <<- old_mf_correlation
        
        # For AoC : for AoC Step Supplementation, we have to take the correct mapping clymene
        mapping_clymene_catfile <<- paste0(AOC_folder, "/aoc_mapping/Mapping_Clymene_STECLoB.csv")
        
        weight_referential <<- input$yelt_weight_ref
        
        ## MJ: For AoC per LoB,  we need the new mapping to create de resulats_aoc table 
        new_mapping <<- input$yelt_mapping_clymene
        new_mapping <<- new_mapping$datapath
        new_mapping <<- fread(new_mapping)
        old_mapping <<- paste0(AOC_folder, "/aoc_mapping/Mapping_Clymene_N_1.csv")
        old_mapping <<- fread(old_mapping)

        if(is.null(weight_referential))
        {
          weight_referential <<- ""
        }else{
          weight_referential <<- weight_referential$datapath
        }
        
        # For AoC : not run 7 or Central -> old supplementation variables
        Run_supplementation <<- old_Run_supplementation
        mf_correlation      <<- old_mf_correlation
        
        # For AoC : we don't want to save the catfile fullsized
        save_YELT_full_size <<- FALSE
        
        expo_data_path <<- ifelse(Import,import_data_path,elt_data_path)
        start_event_id <<- 1
        
        # For AOC : saving the parameters in Inputs_parameters for export
        Input_parameters_1.1$VALUE[15] <<- TNT_floor
        Input_parameters_1.1$VALUE[16] <<- adj_factor_1
        Input_parameters_1.1$VALUE[17] <<- adj_factor_2
        Input_parameters_1.1$VALUE[18] <<- adj_factor_3
        Input_parameters_1.1$VALUE[19] <<- DQR_factor
        Input_parameters_1.1$VALUE[20] <<- YELT_trial_full_size
        Input_parameters_1.1$VALUE[21] <<- enable_weights
        Input_parameters_1.1$VALUE[22] <<- loss_materiality_treshold
        Input_parameters_1.1$VALUE[23] <<- Run_supplementation
        Input_parameters_1.1$VALUE[24] <<- mf_correlation
        Input_parameters_1.1$VALUE[26] <<- YELT_interpolation
        
        source(paste0(app_dir,"/yelt/3 - random_loss_generatorF.R"))
        if(expo_pretreatment==-2)
        {
          source(paste0(app_dir,"/yelt/3 - retreatement_yelt_first.R"))
        }
        source(paste0(app_dir,"/yelt/3 -load_hazard_generators.R"))
        source(paste0(app_dir,"/yelt/3 - yelt_generation.R"))
        
        #YELT_Supplementation
        if(Run_supplementation)
        {
          
          #For AoC : we replace the showing table by an other code who replicate the supplementation
          source(paste0(app_dir,"/supplementation/3 - generalfunctions.R"))
          source(paste0(app_dir,"/supplementation/3 - aoc_supplementation.R"))
          
        }else{
          
          #Reporting 
          source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
          source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
          
        }
      }
      
      # For AOC : the same as 1.1 but with the correct folder ELT
      {
        id_run <<- "1.2"
        
        col_aoc <<- col_aoc + 1
        
        print(paste0("Start YELT for Step ", id_run))
        
        geog_area                 <<- old_geog_area
        hazard_gen                <<- old_hazard_gen
        elt_data_path             <<- input$elt_1.2_aoc
        expo_data_path            <<- input$elt_1.2_aoc
        TNT_floor                 <<- old_TNT_floor 
        adj_factor_1              <<- old_adj_factor_1
        adj_factor_2              <<- old_adj_factor_2
        adj_factor_3              <<- old_adj_factor_3
        DQR_factor                <<- old_DQR_factor
        YELT_trial_full_size      <<- old_YELT_trial_full_size
        loss_materiality_treshold <<- old_loss_materiality_treshold
        enable_weights            <<- old_enable_weights
        YELT_interpolation        <<- old_YELT_interpolation
        Run_supplementation       <<- old_Run_supplementation
        mf_correlation            <<- old_mf_correlation
        
        mapping_clymene_catfile <<- paste0(AOC_folder, "/aoc_mapping/Mapping_Clymene_STECLoB.csv")
        
        weight_referential <<- input$yelt_weight_ref
        
        if(is.null(weight_referential))
        {
          weight_referential <<- ""
        }else{
          weight_referential <<- weight_referential$datapath
        }
        
        save_YELT_full_size <<- FALSE
        
        expo_data_path <<- ifelse(Import,import_data_path,elt_data_path)
        start_event_id <<- 1
        
        Input_parameters_1.2$VALUE[15] <<- TNT_floor
        Input_parameters_1.2$VALUE[16] <<- adj_factor_1
        Input_parameters_1.2$VALUE[17] <<- adj_factor_2
        Input_parameters_1.2$VALUE[18] <<- adj_factor_3
        Input_parameters_1.2$VALUE[19] <<- DQR_factor
        Input_parameters_1.2$VALUE[20] <<- YELT_trial_full_size
        Input_parameters_1.2$VALUE[21] <<- enable_weights
        Input_parameters_1.2$VALUE[22] <<- loss_materiality_treshold
        Input_parameters_1.2$VALUE[23] <<- Run_supplementation
        Input_parameters_1.2$VALUE[24] <<- mf_correlation
        Input_parameters_1.2$VALUE[26] <<- YELT_interpolation
        
        source(paste0(app_dir,"/yelt/3 - random_loss_generatorF.R"))
        if(expo_pretreatment==-2)
        {
          source(paste0(app_dir,"/yelt/3 - retreatement_yelt_first.R"))
        }
        source(paste0(app_dir,"/yelt/3 -load_hazard_generators.R"))
        source(paste0(app_dir,"/yelt/3 - yelt_generation.R"))
        
        #YELT_Supplementation
        if(Run_supplementation)
        {
          
          source(paste0(app_dir,"/supplementation/3 - generalfunctions.R"))
          source(paste0(app_dir,"/supplementation/3 - aoc_supplementation.R"))

        }else{
          
          source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
          source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
          
        }
      }
      
      # For AOC : the same as 1.1 but with the correct folder ELT
      {
        id_run <<- "1.3"
        
        col_aoc <<- col_aoc + 1
        
        print(paste0("Start YELT for Step ", id_run))
        
        geog_area                 <<- old_geog_area
        hazard_gen                <<- old_hazard_gen
        elt_data_path             <<- input$elt_1.3_aoc
        expo_data_path            <<- input$elt_1.3_aoc
        TNT_floor                 <<- old_TNT_floor 
        adj_factor_1              <<- old_adj_factor_1
        adj_factor_2              <<- old_adj_factor_2
        adj_factor_3              <<- old_adj_factor_3
        DQR_factor                <<- old_DQR_factor
        YELT_trial_full_size      <<- old_YELT_trial_full_size
        loss_materiality_treshold <<- old_loss_materiality_treshold
        enable_weights            <<- old_enable_weights
        YELT_interpolation        <<- old_YELT_interpolation
        Run_supplementation       <<- old_Run_supplementation
        mf_correlation            <<- old_mf_correlation
        
        mapping_clymene_catfile <<- paste0(AOC_folder, "/aoc_mapping/Mapping_Clymene_STECLoB.csv")
        
        weight_referential <<- input$yelt_weight_ref
        
        if(is.null(weight_referential))
        {
          weight_referential <<- ""
        }else{
          weight_referential <<- weight_referential$datapath
        }
        
        save_YELT_full_size <<- FALSE
        
        expo_data_path <<- ifelse(Import,import_data_path,elt_data_path)
        start_event_id <<- 1
        
        Input_parameters_1.3$VALUE[15] <<- TNT_floor
        Input_parameters_1.3$VALUE[16] <<- adj_factor_1
        Input_parameters_1.3$VALUE[17] <<- adj_factor_2
        Input_parameters_1.3$VALUE[18] <<- adj_factor_3
        Input_parameters_1.3$VALUE[19] <<- DQR_factor
        Input_parameters_1.3$VALUE[20] <<- YELT_trial_full_size
        Input_parameters_1.3$VALUE[21] <<- enable_weights
        Input_parameters_1.3$VALUE[22] <<- loss_materiality_treshold
        Input_parameters_1.3$VALUE[23] <<- Run_supplementation
        Input_parameters_1.3$VALUE[24] <<- mf_correlation
        Input_parameters_1.3$VALUE[26] <<- YELT_interpolation
        
        source(paste0(app_dir,"/yelt/3 - random_loss_generatorF.R"))
        if(expo_pretreatment==-2)
        {
          source(paste0(app_dir,"/yelt/3 - retreatement_yelt_first.R"))
        }
        source(paste0(app_dir,"/yelt/3 -load_hazard_generators.R"))
        source(paste0(app_dir,"/yelt/3 - yelt_generation.R"))
        
        #YELT_Supplementation
        if(Run_supplementation)
        {
          
          source(paste0(app_dir,"/supplementation/3 - generalfunctions.R"))
          source(paste0(app_dir,"/supplementation/3 - aoc_supplementation.R"))
          
        }else{
          
          source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
          source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
          
        }
      }
      
      # For AOC : the same as 1.1 but with the correct folder ELT
      {
        id_run <<- "1.4"
        
        col_aoc <<- col_aoc + 1
        
        print(paste0("Start YELT for Step ", id_run))
        
        geog_area                 <<- old_geog_area
        hazard_gen                <<- old_hazard_gen
        elt_data_path             <<- input$elt_1.4_aoc
        expo_data_path            <<- input$elt_1.4_aoc
        TNT_floor                 <<- old_TNT_floor 
        adj_factor_1              <<- old_adj_factor_1
        adj_factor_2              <<- old_adj_factor_2
        adj_factor_3              <<- old_adj_factor_3
        DQR_factor                <<- old_DQR_factor
        YELT_trial_full_size      <<- old_YELT_trial_full_size
        loss_materiality_treshold <<- old_loss_materiality_treshold
        enable_weights            <<- old_enable_weights
        YELT_interpolation        <<- old_YELT_interpolation
        Run_supplementation       <<- old_Run_supplementation
        mf_correlation            <<- old_mf_correlation
        
        mapping_clymene_catfile <<- paste0(AOC_folder, "/aoc_mapping/Mapping_Clymene_STECLoB.csv")
        
        weight_referential <<- input$yelt_weight_ref
        
        if(is.null(weight_referential))
        {
          weight_referential <<- ""
        }else{
          weight_referential <<- weight_referential$datapath
        }
        
        save_YELT_full_size <<- FALSE
        
        expo_data_path <<- ifelse(Import,import_data_path,elt_data_path)
        start_event_id <<- 1
        
        Input_parameters_1.4$VALUE[15] <<- TNT_floor
        Input_parameters_1.4$VALUE[16] <<- adj_factor_1
        Input_parameters_1.4$VALUE[17] <<- adj_factor_2
        Input_parameters_1.4$VALUE[18] <<- adj_factor_3
        Input_parameters_1.4$VALUE[19] <<- DQR_factor
        Input_parameters_1.4$VALUE[20] <<- YELT_trial_full_size
        Input_parameters_1.4$VALUE[21] <<- enable_weights
        Input_parameters_1.4$VALUE[22] <<- loss_materiality_treshold
        Input_parameters_1.4$VALUE[23] <<- Run_supplementation
        Input_parameters_1.4$VALUE[24] <<- mf_correlation
        Input_parameters_1.4$VALUE[26] <<- YELT_interpolation
        
        source(paste0(app_dir,"/yelt/3 - random_loss_generatorF.R"))
        if(expo_pretreatment==-2)
        {
          source(paste0(app_dir,"/yelt/3 - retreatement_yelt_first.R"))
        }
        source(paste0(app_dir,"/yelt/3 -load_hazard_generators.R"))
        source(paste0(app_dir,"/yelt/3 - yelt_generation.R"))
        
        #YELT_Supplementation
        if(Run_supplementation)
        {
          
          source(paste0(app_dir,"/supplementation/3 - generalfunctions.R"))
          source(paste0(app_dir,"/supplementation/3 - aoc_supplementation.R"))
          
        }else{
          
          source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
          source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
          
        }
      }
      
      # For AOC : Step 2 - new maps with old weights
      {
        id_run <<- "2"
        
        col_aoc <<- col_aoc + 1
        
        print(paste0("Start YELT for Step ", id_run))
        
        old_geog_area             <<- old_geog_area
        new_geog_area             <<- new_geog_area
        geog_area                 <<- new_geog_area
        hazard_gen                <<- old_hazard_gen
        elt_data_path             <<- new_elt_data_path
        expo_data_path            <<- new_expo_data_path
        TNT_floor                 <<- old_TNT_floor 
        adj_factor_1              <<- old_adj_factor_1
        adj_factor_2              <<- old_adj_factor_2
        adj_factor_3              <<- old_adj_factor_3
        DQR_factor                <<- old_DQR_factor
        YELT_trial_full_size      <<- old_YELT_trial_full_size
        loss_materiality_treshold <<- old_loss_materiality_treshold
        enable_weights            <<- old_enable_weights
        YELT_interpolation        <<- old_YELT_interpolation
        Run_supplementation       <<- old_Run_supplementation
        mf_correlation            <<- old_mf_correlation
        
        mapping_clymene_catfile <<- paste0(AOC_folder, "/aoc_mapping/Mapping_Clymene_STECLoB.csv")
        
        weight_referential <<- input$yelt_weight_ref
        
        if(is.null(weight_referential))
        {
          weight_referential <<- ""
        }else{
          weight_referential <<- weight_referential$datapath
        }
        
        save_YELT_full_size <<- FALSE
        
        expo_data_path <<- ifelse(Import,import_data_path,elt_data_path)
        start_event_id <<- 1
        
        Input_parameters_2$VALUE[15] <<- TNT_floor
        Input_parameters_2$VALUE[16] <<- adj_factor_1
        Input_parameters_2$VALUE[17] <<- adj_factor_2
        Input_parameters_2$VALUE[18] <<- adj_factor_3
        Input_parameters_2$VALUE[19] <<- DQR_factor
        Input_parameters_2$VALUE[20] <<- YELT_trial_full_size
        Input_parameters_2$VALUE[21] <<- enable_weights
        Input_parameters_2$VALUE[22] <<- loss_materiality_treshold
        Input_parameters_2$VALUE[23] <<- Run_supplementation
        Input_parameters_2$VALUE[24] <<- mf_correlation
        Input_parameters_2$VALUE[26] <<- YELT_interpolation
        
        source(paste0(app_dir,"/yelt/3 - random_loss_generatorF.R"))
        if(expo_pretreatment==-2)
        {
          source(paste0(app_dir,"/yelt/3 - retreatement_yelt_first.R"))
        }
        source(paste0(app_dir,"/yelt/3 -load_hazard_generators.R"))
        source(paste0(app_dir,"/yelt/3 - yelt_generation.R"))
        
        #YELT_Supplementation
        if(Run_supplementation)
        {
          
          source(paste0(app_dir,"/supplementation/3 - generalfunctions.R"))
          source(paste0(app_dir,"/supplementation/3 - aoc_supplementation.R"))
          
        }else{
          
          source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
          source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
          
        }
      }
      
      # For AOC : Step 3 - new maps
      {
        id_run <<- "3"
        
        col_aoc <<- col_aoc + 1
        
        print(paste0("Start YELT for Step ", id_run))
        
        geog_area                 <<- new_geog_area
        hazard_gen                <<- old_hazard_gen
        elt_data_path             <<- new_elt_data_path
        expo_data_path            <<- new_expo_data_path
        TNT_floor                 <<- old_TNT_floor 
        adj_factor_1              <<- old_adj_factor_1
        adj_factor_2              <<- old_adj_factor_2
        adj_factor_3              <<- old_adj_factor_3
        DQR_factor                <<- old_DQR_factor
        YELT_trial_full_size      <<- old_YELT_trial_full_size
        loss_materiality_treshold <<- old_loss_materiality_treshold
        enable_weights            <<- new_enable_weights
        YELT_interpolation        <<- old_YELT_interpolation
        Run_supplementation       <<- old_Run_supplementation
        mf_correlation            <<- old_mf_correlation
        
        mapping_clymene_catfile <<- paste0(AOC_folder, "/aoc_mapping/Mapping_Clymene_STECLoB.csv")
        
        weight_referential <<- input$yelt_weight_ref
        
        if(is.null(weight_referential))
        {
          weight_referential <<- ""
        }else{
          weight_referential <<- weight_referential$datapath
        }
        
        save_YELT_full_size <<- FALSE
        
        expo_data_path <<- ifelse(Import,import_data_path,elt_data_path)
        start_event_id <<- 1
        
        Input_parameters_3$VALUE[15] <<- TNT_floor
        Input_parameters_3$VALUE[16] <<- adj_factor_1
        Input_parameters_3$VALUE[17] <<- adj_factor_2
        Input_parameters_3$VALUE[18] <<- adj_factor_3
        Input_parameters_3$VALUE[19] <<- DQR_factor
        Input_parameters_3$VALUE[20] <<- YELT_trial_full_size
        Input_parameters_3$VALUE[21] <<- enable_weights
        Input_parameters_3$VALUE[22] <<- loss_materiality_treshold
        Input_parameters_3$VALUE[23] <<- Run_supplementation
        Input_parameters_3$VALUE[24] <<- mf_correlation
        Input_parameters_3$VALUE[26] <<- YELT_interpolation
        
        source(paste0(app_dir,"/yelt/3 - random_loss_generatorF.R"))
        if(expo_pretreatment==-2)
        {
          source(paste0(app_dir,"/yelt/3 - retreatement_yelt_first.R"))
        }
        source(paste0(app_dir,"/yelt/3 -load_hazard_generators.R"))
        source(paste0(app_dir,"/yelt/3 - yelt_generation.R"))
        
        #YELT_Supplementation
        if(Run_supplementation)
        {
          
          source(paste0(app_dir,"/supplementation/3 - generalfunctions.R"))
          source(paste0(app_dir,"/supplementation/3 - aoc_supplementation.R"))
          
        }else{
          
          source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
          source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
          
        }
      }
      
      # For AOC : Step 4 - new frequencies
      {
        id_run <<- "4"
        
        col_aoc <<- col_aoc + 1
        
        print(paste0("Start YELT for Step ", id_run))
        
        geog_area                 <<- new_geog_area
        old_hazard_gen            <<- old_hazard_gen
        new_hazard_gen            <<- new_hazard_gen
        elt_data_path             <<- new_elt_data_path
        expo_data_path            <<- new_expo_data_path
        TNT_floor                 <<- old_TNT_floor 
        adj_factor_1              <<- old_adj_factor_1
        adj_factor_2              <<- old_adj_factor_2
        adj_factor_3              <<- old_adj_factor_3
        DQR_factor                <<- old_DQR_factor
        YELT_trial_full_size      <<- old_YELT_trial_full_size
        loss_materiality_treshold <<- old_loss_materiality_treshold
        enable_weights            <<- new_enable_weights
        YELT_interpolation        <<- old_YELT_interpolation
        Run_supplementation       <<- old_Run_supplementation
        mf_correlation            <<- old_mf_correlation
        
        mapping_clymene_catfile <<- paste0(AOC_folder, "/aoc_mapping/Mapping_Clymene_STECLoB.csv")
        
        weight_referential <<- input$yelt_weight_ref
        
        if(is.null(weight_referential))
        {
          weight_referential <<- ""
        }else{
          weight_referential <<- weight_referential$datapath
        }
        
        save_YELT_full_size <<- FALSE
        
        expo_data_path <<- ifelse(Import,import_data_path,elt_data_path)
        start_event_id <<- new_start_event_id
        
        Input_parameters_4$VALUE[15] <<- TNT_floor
        Input_parameters_4$VALUE[16] <<- adj_factor_1
        Input_parameters_4$VALUE[17] <<- adj_factor_2
        Input_parameters_4$VALUE[18] <<- adj_factor_3
        Input_parameters_4$VALUE[19] <<- DQR_factor
        Input_parameters_4$VALUE[20] <<- YELT_trial_full_size
        Input_parameters_4$VALUE[21] <<- enable_weights
        Input_parameters_4$VALUE[22] <<- loss_materiality_treshold
        Input_parameters_4$VALUE[23] <<- Run_supplementation
        Input_parameters_4$VALUE[24] <<- mf_correlation
        Input_parameters_4$VALUE[26] <<- YELT_interpolation
        
        source(paste0(app_dir,"/yelt/3 - random_loss_generatorF.R"))
        if(expo_pretreatment==-2)
        {
          source(paste0(app_dir,"/yelt/3 - retreatement_yelt_first.R"))
        }
        source(paste0(app_dir,"/yelt/3 -load_hazard_generators.R"))
        source(paste0(app_dir,"/yelt/3 - yelt_generation.R"))
        
        #YELT_Supplementation
        if(Run_supplementation)
        {
          
          source(paste0(app_dir,"/supplementation/3 - generalfunctions.R"))
          source(paste0(app_dir,"/supplementation/3 - aoc_supplementation.R"))
          
        }else{
          
          source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
          source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
        
        }
      }
      
      # For AOC : Step 5 - new severity and TNT floor
      {
        id_run <<- "5"
        
        col_aoc <<- col_aoc + 1
        
        print(paste0("Start YELT for Step ", id_run))
        
        geog_area                 <<- new_geog_area
        old_hazard_gen            <<- new_hazard_gen
        new_hazard_gen            <<- new_hazard_gen
        elt_data_path             <<- new_elt_data_path
        expo_data_path            <<- new_expo_data_path
        TNT_floor                 <<- new_TNT_floor 
        adj_factor_1              <<- old_adj_factor_1
        adj_factor_2              <<- old_adj_factor_2
        adj_factor_3              <<- old_adj_factor_3
        DQR_factor                <<- old_DQR_factor
        YELT_trial_full_size      <<- old_YELT_trial_full_size
        loss_materiality_treshold <<- old_loss_materiality_treshold
        enable_weights            <<- new_enable_weights
        YELT_interpolation        <<- old_YELT_interpolation
        Run_supplementation       <<- old_Run_supplementation
        mf_correlation            <<- old_mf_correlation
        
        mapping_clymene_catfile <<- paste0(AOC_folder, "/aoc_mapping/Mapping_Clymene_STECLoB.csv")
        
        weight_referential <<- input$yelt_weight_ref
        
        if(is.null(weight_referential))
        {
          weight_referential <<- ""
        }else{
          weight_referential <<- weight_referential$datapath
        }
        
        save_YELT_full_size <<- FALSE
        
        expo_data_path <<-ifelse(Import,import_data_path,elt_data_path)
        start_event_id <<- new_start_event_id
        
        Input_parameters_5$VALUE[15] <<- TNT_floor
        Input_parameters_5$VALUE[16] <<- adj_factor_1
        Input_parameters_5$VALUE[17] <<- adj_factor_2
        Input_parameters_5$VALUE[18] <<- adj_factor_3
        Input_parameters_5$VALUE[19] <<- DQR_factor
        Input_parameters_5$VALUE[20] <<- YELT_trial_full_size
        Input_parameters_5$VALUE[21] <<- enable_weights
        Input_parameters_5$VALUE[22] <<- loss_materiality_treshold
        Input_parameters_5$VALUE[23] <<- Run_supplementation
        Input_parameters_5$VALUE[24] <<- mf_correlation
        Input_parameters_5$VALUE[26] <<- YELT_interpolation
        
        source(paste0(app_dir,"/yelt/3 - random_loss_generatorF.R"))
        if(expo_pretreatment==-2)
        {
          source(paste0(app_dir,"/yelt/3 - retreatement_yelt_first.R"))
        }
        source(paste0(app_dir,"/yelt/3 -load_hazard_generators.R"))
        source(paste0(app_dir,"/yelt/3 - yelt_generation.R"))
        
        #YELT_Supplementation
        if(Run_supplementation)
        {
          
          source(paste0(app_dir,"/supplementation/3 - generalfunctions.R"))
          source(paste0(app_dir,"/supplementation/3 - aoc_supplementation.R"))
          
        }else{
          
          source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
          source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
        
        }
      }
      
      # For AOC : Step 6 - new adjustments
      {
        id_run <<- "6"
        
        col_aoc <<- col_aoc + 1
        
        print(paste0("Start YELT for Step ", id_run))
        
        geog_area                 <<- new_geog_area
        hazard_gen                <<- new_hazard_gen
        elt_data_path             <<- new_elt_data_path
        expo_data_path            <<- new_expo_data_path
        TNT_floor                 <<- new_TNT_floor 
        adj_factor_1              <<- new_adj_factor_1
        adj_factor_2              <<- new_adj_factor_2
        adj_factor_3              <<- new_adj_factor_3
        DQR_factor                <<- new_DQR_factor
        YELT_trial_full_size      <<- old_YELT_trial_full_size
        loss_materiality_treshold <<- old_loss_materiality_treshold
        enable_weights            <<- new_enable_weights
        YELT_interpolation        <<- old_YELT_interpolation
        Run_supplementation       <<- old_Run_supplementation
        mf_correlation            <<- old_mf_correlation
        
        mapping_clymene_catfile <<- paste0(AOC_folder, "/aoc_mapping/Mapping_Clymene_STECLoB.csv")
        
        weight_referential <<- input$yelt_weight_ref
        
        if(is.null(weight_referential))
        {
          weight_referential <<- ""
        }else{
          weight_referential <<- weight_referential$datapath
        }
        
        save_YELT_full_size <<- FALSE
        
        expo_data_path <<- ifelse(Import,import_data_path,elt_data_path)
        start_event_id <<- new_start_event_id
        
        Input_parameters_6$VALUE[15] <<- TNT_floor
        Input_parameters_6$VALUE[16] <<- adj_factor_1
        Input_parameters_6$VALUE[17] <<- adj_factor_2
        Input_parameters_6$VALUE[18] <<- adj_factor_3
        Input_parameters_6$VALUE[19] <<- DQR_factor
        Input_parameters_6$VALUE[20] <<- YELT_trial_full_size
        Input_parameters_6$VALUE[21] <<- enable_weights
        Input_parameters_6$VALUE[22] <<- loss_materiality_treshold
        Input_parameters_6$VALUE[23] <<- Run_supplementation
        Input_parameters_6$VALUE[24] <<- mf_correlation
        Input_parameters_6$VALUE[26] <<- YELT_interpolation
        
        source(paste0(app_dir,"/yelt/3 - random_loss_generatorF.R"))
        if(expo_pretreatment==-2)
        {
          source(paste0(app_dir,"/yelt/3 - retreatement_yelt_first.R"))
        }
        source(paste0(app_dir,"/yelt/3 -load_hazard_generators.R"))
        source(paste0(app_dir,"/yelt/3 - yelt_generation.R"))
        
        #YELT_Supplementation
        if(Run_supplementation)
        {
          
          source(paste0(app_dir,"/supplementation/3 - generalfunctions.R"))
          source(paste0(app_dir,"/supplementation/3 - aoc_supplementation.R"))
          
        }else{
          
          source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
          source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
        
        }
      }
      
      # For AOC : Step 7 - new supplementation and Central
      {
        
        # For AOC : First, we start with the 7th step
        id_run <<- "7"

        col_aoc <<- col_aoc + 1
        
        print(paste0("Start YELT for Step ", id_run))
        
        geog_area                 <<- new_geog_area
        hazard_gen                <<- new_hazard_gen
        elt_data_path             <<- new_elt_data_path
        expo_data_path            <<- new_expo_data_path
        TNT_floor                 <<- new_TNT_floor 
        adj_factor_1              <<- new_adj_factor_1
        adj_factor_2              <<- new_adj_factor_2
        adj_factor_3              <<- new_adj_factor_3
        DQR_factor                <<- new_DQR_factor
        YELT_trial_full_size      <<- old_YELT_trial_full_size
        loss_materiality_treshold <<- old_loss_materiality_treshold
        enable_weights            <<- new_enable_weights
        YELT_interpolation        <<- old_YELT_interpolation
        Run_supplementation       <<- new_Run_supplementation
        mf_correlation            <<- new_mf_correlation
        
        # For AOC : we take the current mapping
        mapping_clymene_catfile <<- input$yelt_mapping_clymene
        mapping_clymene_catfile <<- mapping_clymene_catfile$datapath
        
        weight_referential <<- input$yelt_weight_ref
        
        if(is.null(weight_referential))
        {
          weight_referential <<- ""
        }else{
          weight_referential <<- weight_referential$datapath
        }
        
        save_YELT_full_size <<- FALSE
        
        expo_data_path <<- ifelse(Import,import_data_path,elt_data_path)
        start_event_id <<- new_start_event_id
        
        Input_parameters_7$VALUE[15] <<- TNT_floor
        Input_parameters_7$VALUE[16] <<- adj_factor_1
        Input_parameters_7$VALUE[17] <<- adj_factor_2
        Input_parameters_7$VALUE[18] <<- adj_factor_3
        Input_parameters_7$VALUE[19] <<- DQR_factor
        Input_parameters_7$VALUE[20] <<- YELT_trial_full_size
        Input_parameters_7$VALUE[21] <<- enable_weights
        Input_parameters_7$VALUE[22] <<- loss_materiality_treshold
        Input_parameters_7$VALUE[23] <<- Run_supplementation
        Input_parameters_7$VALUE[24] <<- mf_correlation
        Input_parameters_7$VALUE[26] <<- YELT_interpolation
        
        source(paste0(app_dir,"/yelt/3 - random_loss_generatorF.R"))
        if(expo_pretreatment==-2)
        {
          source(paste0(app_dir,"/yelt/3 - retreatement_yelt_first.R"))
        }
        source(paste0(app_dir,"/yelt/3 -load_hazard_generators.R"))
        source(paste0(app_dir,"/yelt/3 - yelt_generation.R"))
        
        #YELT_Supplementation
        if(Run_supplementation)
        {
          
          source(paste0(app_dir,"/supplementation/3 - generalfunctions.R"))
         
          # For AOC : this variable is used to save the distribution selection for supplementation. Indeed, we have to re-use the same distribution for the central step
          cpt <<- 1
          
          # For AOC : showing Table supplementation. NB : the central step for supplementation is now include in the showing table
          showTab(inputId = "nav_tab", target = "tab_suppf")
          updateTabsetPanel(session, "nav_tab", selected = "tab_suppf")
          
        }else{
          
          #Reporting for Step 7
          source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
          source(paste0(app_dir,"/yelt/3 - report_downsizing.R")) 
          
          # Run Central when there is no supplementation 
          {
            id_run <<- "Central"
          
            if(AOC=="Yes"){col_aoc <<- col_aoc + 1}
            
            print(paste0("Start YELT for Step ", id_run))
            
            geog_area                 <<- new_geog_area
            hazard_gen                <<- new_hazard_gen
            elt_data_path             <<- new_elt_data_path
            expo_data_path            <<- new_expo_data_path
            TNT_floor                 <<- new_TNT_floor 
            adj_factor_1              <<- new_adj_factor_1
            adj_factor_2              <<- new_adj_factor_2
            adj_factor_3              <<- new_adj_factor_3
            DQR_factor                <<- new_DQR_factor
            YELT_trial_full_size      <<- new_YELT_trial_full_size
            loss_materiality_treshold <<- new_loss_materiality_treshold
            enable_weights            <<- new_enable_weights
            YELT_interpolation        <<- new_YELT_interpolation
            Run_supplementation       <<- new_Run_supplementation
            mf_correlation            <<- new_mf_correlation
            
            mapping_clymene_catfile <<- input$yelt_mapping_clymene
            mapping_clymene_catfile <<- mapping_clymene_catfile$datapath
            
            weight_referential <<- input$yelt_weight_ref
            
            if(is.null(weight_referential))
            {
              weight_referential <<- ""
            }else{
              weight_referential <<- weight_referential$datapath
            }
            
            save_YELT_full_size <<- input$yelt_save_full
            
            expo_data_path <<- ifelse(Import,import_data_path,elt_data_path)
            start_event_id <<- new_start_event_id
            
            source(paste0(app_dir,"/yelt/3 - random_loss_generatorF.R"))
            if(expo_pretreatment==-2)
            {
              source(paste0(app_dir,"/yelt/3 - retreatement_yelt_first.R"))
            }
            source(paste0(app_dir,"/yelt/3 -load_hazard_generators.R"))
            source(paste0(app_dir,"/yelt/3 - yelt_generation.R"))
            
            #Reporting Central
            source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
            source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
            
            updateTabsetPanel(session, "nav_tab",selected = "tab_start")
            
            showModal(modalDialog(
              title     = "YELT Done",
              easyClose = T,
              footer    = NULL
            ))
          }
        }
      }
      
    }else{
      
      # For AOC : Central Run without AOC
      
      id_run <<- "Central"
      
      print("Start YELT without AoC")
      
      geog_area                 <<- new_geog_area
      hazard_gen                <<- new_hazard_gen
      elt_data_path             <<- new_elt_data_path
      expo_data_path            <<- new_expo_data_path
      TNT_floor                 <<- new_TNT_floor 
      adj_factor_1              <<- new_adj_factor_1
      adj_factor_2              <<- new_adj_factor_2
      adj_factor_3              <<- new_adj_factor_3
      DQR_factor                <<- new_DQR_factor
      YELT_trial_full_size      <<- new_YELT_trial_full_size
      loss_materiality_treshold <<- new_loss_materiality_treshold
      enable_weights            <<- new_enable_weights
      YELT_interpolation        <<- new_YELT_interpolation
      Run_supplementation       <<- new_Run_supplementation
      mf_correlation            <<- new_mf_correlation

      mapping_clymene_catfile <<- input$yelt_mapping_clymene
      mapping_clymene_catfile <<- mapping_clymene_catfile$datapath
      
      weight_referential <<- input$yelt_weight_ref
      
      if(is.null(weight_referential))
      {
        weight_referential <<- ""
      }else{
        weight_referential <<- weight_referential$datapath
      }
      
      save_YELT_full_size <<- input$yelt_save_full
      
      expo_data_path <<- ifelse(Import,import_data_path,elt_data_path)
      start_event_id <<- new_start_event_id
      
      source(paste0(app_dir,"/yelt/3 - random_loss_generatorF.R"))
      if(expo_pretreatment==-2)
      {
        source(paste0(app_dir,"/yelt/3 - retreatement_yelt_first.R"))
      }
      source(paste0(app_dir,"/yelt/3 -load_hazard_generators.R"))
      source(paste0(app_dir,"/yelt/3 - yelt_generation.R"))
      
      #YELT_Supplementation
      if(Run_supplementation)
      {
        
        source(paste0(app_dir,"/supplementation/3 - generalfunctions.R"))
        showTab(inputId = "nav_tab", target = "tab_suppf")
        updateTabsetPanel(session, "nav_tab", selected = "tab_suppf")
      
      }else{
        
        source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
        source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
        updateTabsetPanel(session, "nav_tab",selected = "tab_start")
        showModal(modalDialog(
          title     = "YELT Done",
          easyClose = T,
          footer    = NULL
        ))
      }
    }
  })
  
  #Data visualisation button
  observeEvent(input$data_visu_button,{
    
      showModal(modalDialog(
        title     = "Running data visualisation tool",
        easyClose = F,
        footer    = NULL
      ))
    
    rm(peril) #to avoid problems if runned several time on different perils. 
    
    dir.create(paste0(global_output,"/Inputs"))
    
    weight_referential <<- input$visu_weight_ref
    
    if(is.null(weight_referential))
    {
      weight_referential <<- ""
    }else{
      weight_referential <<- weight_referential$datapath
    }
    
    global_output <<- paste(input$house_output_global,UUID_output,sep= "/")
    
    expo_data_path <<- input$data_visu_mapped_expo
    area_data_path <<- input$data_visu_area
    ELT_data_path <<-input$data_visu_elt
    
   
    
    if (!exists("peril")){
      if (peril_type=="TE"){
        peril<<-"TE"
      }else{
        peril<<-"CF"
      }
    }
    
    
    #functions neeeded for data retreatment
    source(paste0(app_dir,"/start/0 - functions_load_gross_clymene_exposure.R"))  
    source(paste0(app_dir,"/start/0 - functions_vulnerability.R"))
    
    
    if(input$start_visu_expo){
      
    #data retreatment
    source(paste0(app_dir,"/data_visualisation/4 - inputs_exposure_visualisation_retreatment.R"))
    
    #Run exposure visualisation
    #source(paste0(app_dir,"/data_visualisation/4 - exposure_visualisation.R"))
    source(paste0(app_dir,"/data_visualisation/4 - exposure_visualisation.R"))
    }
    
   
    
    if(input$start_visu_ELT & (peril=="TE" | (peril=="CF" & input$elt_visu_conflag_peril=="Gaz leak"))){
     
      #data retreatment
      source(paste0(app_dir,"/data_visualisation/4 - inputs_ELT_visualisation_retreatment.R"))
      
      #Run TNT cost visualisation
      source(paste0(app_dir,"/data_visualisation/4 - TNT_cost_visualisation.R"))

      
    }
    
    if(input$start_visu_ELT & (peril=="CF" & input$elt_visu_conflag_peril=="Industrial site failure")){
     
      #data retreatment
      source(paste0(app_dir,"/data_visualisation/4 - inputs_ELT_visualisation_retreatment.R"))
      
      #Run TNT cost visualisation
      source(paste0(app_dir,"/data_visualisation/4 - TNT_cost_visualisation_indus.R"))
      
      
    }
    
    if(input$start_visu_weight & peril=="TE"){
      
      #data retreatment
      source(paste0(app_dir,"/data_visualisation/4 - inputs_weighted_map_visualisation_retreatment.R"))
      
      #Run TNT cost visualisation
      source(paste0(app_dir,"/data_visualisation/4 - weighted_maps_visualisation.R"))
      
      
    }
    
    showModal(modalDialog(
      title     = "Data visualisation run is now over",
      easyClose = T,
      footer    = NULL
    ))
    
    
  })
  
  #SUPPF Button
  observeEvent(input$suppf_button, {
    
    #Get back variable from suppf tab (Folder for supplementation)
    set.seed(0)

    O.Main <- list() 
    
    Input.format  <<- input$suppf_format
    I.Main$Folder <<- input$suppf_supp_folder
    
    # For AOC : new variables use for the central run
    new_Input.format      <<- Input.format
    new_suppf_supp_folder <<- I.Main$Folder
    
    # For AoC : new folders for outputs which include the id_run
    dir.create(paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)),recursive = T)
    file.copy(paste(I.Main$Folder,dir(I.Main$Folder,pattern = ".csv"),sep="/"), paste0(global_output,paste0("/Inputs/Supp/Supp_", id_run)), overwrite = TRUE)
    
    I.Main        <<- I.Main
    corr_prop_oth <<- as.double(input$suppf_correlation)
    
    # For AOC : new variables use for the central run
    new_corr_prop_oth <<- corr_prop_oth
    
    # For AoC : saving the parameters
    if(id_run == "7"){
      Input_parameters_7$VALUE[27] <- corr_prop_oth
      Input_parameters_7$VALUE[28] <- Input.format
      Input_parameters_7           <<- Input_parameters_7
    }else if (id_run == "Central"){
      Input_parameters$VALUE[27] <- corr_prop_oth
      Input_parameters$VALUE[28] <- Input.format
      Input_parameters           <<- Input_parameters
    }
    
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
    
    supplementation_action()
    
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
      
      # For AoC : putting the central step just before the end of the run if LoB_step2 > 0 (first case)
      if(AOC == 'Yes'){
        id_run <<- "Central"
        
        col_aoc <<- col_aoc + 1
        
        print(paste0("Start YELT for Step ", id_run))
        
        geog_area                 <<- new_geog_area
        hazard_gen                <<- new_hazard_gen
        elt_data_path             <<- new_elt_data_path
        expo_data_path            <<- new_expo_data_path
        TNT_floor                 <<- new_TNT_floor 
        adj_factor_1              <<- new_adj_factor_1
        adj_factor_2              <<- new_adj_factor_2
        adj_factor_3              <<- new_adj_factor_3
        DQR_factor                <<- new_DQR_factor
        YELT_trial_full_size      <<- new_YELT_trial_full_size
        loss_materiality_treshold <<- new_loss_materiality_treshold
        enable_weights            <<- new_enable_weights
        YELT_interpolation        <<- new_YELT_interpolation
        Run_supplementation       <<- new_Run_supplementation
        mf_correlation            <<- new_mf_correlation
        
        mapping_clymene_catfile <<- input$yelt_mapping_clymene
        mapping_clymene_catfile <<- mapping_clymene_catfile$datapath
        
        weight_referential <<- input$yelt_weight_ref
        
        if(is.null(weight_referential))
        {
          weight_referential <<- ""
        }else{
          weight_referential <<- weight_referential$datapath
        }
        
        save_YELT_full_size <<- input$yelt_save_full
        
        expo_data_path <<- ifelse(Import,import_data_path,elt_data_path)
        
        source(paste0(app_dir,"/yelt/3 - random_loss_generatorF.R"))
        if(expo_pretreatment==-2)
        {
          source(paste0(app_dir,"/yelt/3 - retreatement_yelt_first.R"))
        }
        source(paste0(app_dir,"/yelt/3 -load_hazard_generators.R"))
        source(paste0(app_dir,"/yelt/3 - yelt_generation.R"))
        
        #YELT_Supplementation
        if(Run_supplementation)
        {
          
          source(paste0(app_dir,"/supplementation/3 - generalfunctions.R"))
          cpt <<- 1
          source(paste0(app_dir,"/supplementation/3 - aoc_supplementation.R"))
          
        }
      }
      
      if(id_run == "Central"){
        updateTabsetPanel(session, "nav_tab",selected = "tab_start")
        showModal(modalDialog(
          title     = "YELT Done",
          easyClose = T,
          footer    = NULL
        ))
      }
    }
  })
  
  #SUPPP Button
  observeEvent(input$suppp_button,{
    #Action button
    
    #Incrementation loop
    if(LoB_step1!=0)
    {
      #Stock and write
      
      
      LoB_tmp$Distribution <<- input$suppp_distribution
      LoB_tmp$Sev          <- fits[[as.integer(substr(LoB_tmp$Distribution,1,1))]]$Sev
      LoB_tmp              <<- LoB_tmp
      
      # For AOC : storage of distribution for re-use it in the Central run
      if(id_run == "7"){
        if (cpt == 1){
          dist_for_central <- c(LoB_tmp$Distribution)
          cpt              <- cpt + 1
          cpt               <<- cpt
          dist_for_central <<- dist_for_central
        }else{
          dist_for_central <- cbind(dist_for_central, LoB_tmp$Distribution)
          cpt              <- cpt + 1
          cpt              <<- cpt
          dist_for_central <<- dist_for_central
        }
      }
      
      # For AoC : new folders for outputs
      write.distr(LoB_tmp$Sev,paste(global_output,paste0("/Outputs/2.Severity/Supp_", id_run,"/Severity_"),LoB_tmp$LoB,".csv",sep=""),sep=",",dec=".", type="liability")
      
      LoB_tmp$fits              <<- fits
      I.Severity$Scenarios$LoBs <<- c(I.Severity$Scenarios$LoBs,list(LoB_tmp))
      LoB_tmp                   <<- LoB_tmp
      
      if(id_run == "Central"){
        Input_parameters    <<- Summary_of_Input_parameters.addNew(Input_parameters, c(paste("Choosen Severity Scenario Model for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))
      }
      if (id_run == "7"){
        Input_parameters_7  <<- Summary_of_Input_parameters.addNew(Input_parameters_7, c(paste("Choosen Severity Scenario Model for",LoB_tmp$LoB,sep=" ")), c(LoB_tmp$Distribution))
      }
      
      destroy(c("fits", "tmp_error","lob_freq_info"))
      print(paste("Severity calibration LoB:", LoB_tmp$LoB,"completed.",sep=" "))
      
      LoB_step1 <<- LoB_step1 + 1
      
      supplementation_action()
      
      showNotification("Next Lob.")
      
    }else{
      
      source(paste0(app_dir,"/supplementation/3 - fit_frequency.R"))
      source(paste0(app_dir,"/supplementation/3 - fit_scenar_param.R"))
      source(paste0(app_dir,"/supplementation/3 - fit_scenar_poisson.R"))
      source(paste0(app_dir,"/supplementation/3 - fit_scenar_negbin.R"))
      source(paste0(app_dir,"/supplementation/3 - scenar_graphicalfunctions.R"))
      print("Supplementation done.")
      
    }
    
  })
  
  #Supplementation function
  supplementation_action <- function()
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
       
        update_tab_suppp(run_indice,LoB_step1,lob_names_fit)
        
        showTab(inputId = "nav_tab", target = "tab_suppp")
       
        updateTabsetPanel(session, "nav_tab",selected = "tab_suppp")
        
      }
    }

    if(LoB_step1>length(lob_names_fit))
    {
      
      run_indice<<-run_indice+1
      LoB_step1<<-0

    }
  
    if(run_indice >length(Zones_simu_results) & LoB_step1==0)
    {
      
      update_tab_suppp(run_indice,LoB_step1,lob_names_fit)
      run_indice <<- run_indice - 1
      
      source(paste0(app_dir,"/supplementation/3 - save_inputs.R"))
      source(paste0(app_dir,"/supplementation/3 - random_loss_generator.R"))
      source(paste0(app_dir,"/yelt/3 - report_downsizing_functions.R"))
      source(paste0(app_dir,"/yelt/3 - report_downsizing.R"))
      
      # For AoC : putting the central step just before the end of the run if run_indice >length(Zones_simu_results) & LoB_step1==0 (second case)
      if(AOC == 'Yes'){
        id_run <<- "Central"
        
        if(AOC == "Yes"){col_aoc <<- col_aoc + 1}
        
        print(paste0("Start YELT for Step ", id_run))
        
        geog_area                 <<- new_geog_area
        hazard_gen                <<- new_hazard_gen
        elt_data_path             <<- new_elt_data_path
        expo_data_path            <<- new_expo_data_path
        TNT_floor                 <<- new_TNT_floor 
        adj_factor_1              <<- new_adj_factor_1
        adj_factor_2              <<- new_adj_factor_2
        adj_factor_3              <<- new_adj_factor_3
        DQR_factor                <<- new_DQR_factor
        YELT_trial_full_size      <<- new_YELT_trial_full_size
        loss_materiality_treshold <<- new_loss_materiality_treshold
        enable_weights            <<- new_enable_weights
        YELT_interpolation        <<- new_YELT_interpolation
        Run_supplementation       <<- new_Run_supplementation
        mf_correlation            <<- new_mf_correlation
        
        mapping_clymene_catfile <<- input$yelt_mapping_clymene
        mapping_clymene_catfile <<- mapping_clymene_catfile$datapath
        
        weight_referential <<- input$yelt_weight_ref
        
        if(is.null(weight_referential))
        {
          weight_referential <<- ""
        }else{
          weight_referential <<- weight_referential$datapath
        }
        
        save_YELT_full_size <<- input$yelt_save_full
        
        expo_data_path <<- ifelse(Import,import_data_path,elt_data_path)
        
        source(paste0(app_dir,"/yelt/3 - random_loss_generatorF.R"))
        if(expo_pretreatment==-2)
        {
          source(paste0(app_dir,"/yelt/3 - retreatement_yelt_first.R"))
        }
        source(paste0(app_dir,"/yelt/3 -load_hazard_generators.R"))
        source(paste0(app_dir,"/yelt/3 - yelt_generation.R"))
        
        #YELT_Supplementation
        if(Run_supplementation)
        {
          source(paste0(app_dir,"/supplementation/3 - generalfunctions.R"))
          cpt <<- 1
          source(paste0(app_dir,"/supplementation/3 - aoc_supplementation.R"))
          
        }
      }
      
      if(id_run == "Central"){
          updateTabsetPanel(session, "nav_tab",selected = "tab_start")
          showModal(modalDialog(
          title     = "YELT Done",
          easyClose = T,
          footer    = NULL
        ))
      }
    }
  }
  
  update_tab_suppp <- function(run_indice,LoB_step,lob_names_fit)
  {
    # For AoC : new folders for outputs
    csvgridview               <- read.csv(paste0(global_output,paste0("/Outputs/2.Severity/Supp_",id_run,"/fitting_errors.csv")))
    CSVgridview_lob_freq_info <- read.csv(paste0(global_output,paste0("/Outputs/2.Severity/Supp_",id_run,"/lob_freq_info.csv")))
    picturbebox01             <- paste0(global_output,paste0("/Outputs/2.Severity/Supp_",id_run,"/fitted_models.jpeg"))
    
    options(scipen = 20)
    
    #Name tab
    output$tab_supp_name = renderText({
      lob_names_fit[LoB_step]
    })
  
    #Name title tab
    output$tilte_supp_tab = renderText({
      paste("RunID",run_indice, "Severity distribution fit for", lob_names_fit[LoB_step],"scenarios - LoB",LoB_step1,"on",length(lob_names_fit))
    })
    
    #Name title tab
    output$name_supp_distribution = renderText({
      paste("Severity distribution fit for", lob_names_fit[LoB_step],"scenarios - LoB",LoB_step1,"on",length(lob_names_fit))
    })
    
    output$supp_fitted_model <- renderUI({
      # if(is.null(input$files)) return(NULL)
      do.call(tagList, list(imageOutput("fitted_model_jpg")))
    })
  
    local({
      output[["fitted_model_jpg"]] <-
        renderImage({
          list(src = picturbebox01,width="800px",height="800px")
        }, deleteFile = FALSE)
    })
    
    #Update tab 
    #INITIALISIATION TABLEAUX SUPPLEMENTATION 
    #Table distirbution
    
    temp = tableData1$dtv
    names(temp)=names(csvgridview)
    temp[,1]= csvgridview$model
    temp[,2]= csvgridview$fitting.error
    temp[,3]= csvgridview$Share.of.losses.above.PML
    tableData1$dtv=temp
    #Check value
    
    temp = tableData2$dlv
    names(temp)=names(CSVgridview_lob_freq_info)
    temp[,1]= CSVgridview_lob_freq_info$Basis.or.LoB
    temp[,2]= CSVgridview_lob_freq_info$Frequency.distrib
    temp[,3]= CSVgridview_lob_freq_info$Frequency.mean
    temp[,4]= CSVgridview_lob_freq_info$Frequency.var
    temp[,5]= CSVgridview_lob_freq_info$r
    temp[,6]= CSVgridview_lob_freq_info$p
    tableData2$dlv=temp
  }
  
  autofill_input <- function(all_inputs_csv)
  {

    autofill_input_choice(all_inputs_csv,1,"textinput","house_output_global",session)

    autofill_input_choice(all_inputs_csv,2,"radiogroupbuttons","start_choice_type",session)
    autofill_input_choice(all_inputs_csv,3,"textinput","start_iso_name",session)
    autofill_input_choice(all_inputs_csv,4,"textinput","start_currency",session)
  
    autofill_input_choice(all_inputs_csv,5,"fileinput","start_local_mode_ref",session)
    if(is.null(input$start_local_mode_ref))
    {
      Clymene_referential <<- all_inputs_csv[5,2]
    }
    autofill_input_choice(all_inputs_csv,6,"fileinput","start_notus_expo",session)
    if(is.null(input$start_notus_expo))
    {
      Notus_Cube <<- all_inputs_csv[6,2]
    }
    autofill_input_choice(all_inputs_csv,7,"checkboxinput","start_check_import",session)
    autofill_input_choice(all_inputs_csv,8,"checkboxinput","start_check_elt",session)
    autofill_input_choice(all_inputs_csv,9,"checkboxinput","start_check_yelt",session)
    
    autofill_input_choice(all_inputs_csv,10,"textinput","icd_expo_folder",session)
    autofill_input_choice(all_inputs_csv,11,"textinput","icd_iso2_clymene",session)
    autofill_input_choice(all_inputs_csv,12,"textinput","icd_site_file",session)
    autofill_input_choice(all_inputs_csv,13,"textinput","icd_extraction_is",session)
    
    autofill_input_choice(all_inputs_csv,14,"textinput","elt_dr_treshold",session)
    autofill_input_choice(all_inputs_csv,15,"textinput","elt_area_grid",session)
    autofill_input_choice(all_inputs_csv,16,"textinput","elt_multithread",session)
    autofill_input_choice(all_inputs_csv,17,"textinput","elt_eachthread",session)
    autofill_input_choice(all_inputs_csv,18,"selectinput","elt_number_tonnage",session)
    autofill_input_choice(all_inputs_csv,19,"textinput","elt_indus_surface",session)
    autofill_input_choice(all_inputs_csv,20,"textinput","elt_indus_grid",session)
    autofill_input_choice(all_inputs_csv,21,"radiogroupbuttons","elt_conflag_peril",session)
    autofill_input_choice(all_inputs_csv,22,"textinput","elt_mapped_expo",session)
    autofill_input_choice(all_inputs_csv,23,"textinput","elt_area",session)

    autofill_input_choice(all_inputs_csv,24,"textinput","yelt_elt",session)
    autofill_input_choice(all_inputs_csv,25,"textinput","yelt_area",session)
    autofill_input_choice(all_inputs_csv,26,"awesomecheckbox","yelt_loss_supp",session)
    autofill_input_choice(all_inputs_csv,27,"textinput","yelt_correl_miss_factors",session)
    autofill_input_choice(all_inputs_csv,28,"awesomecheckbox","yelt_save_full",session)
    autofill_input_choice(all_inputs_csv,29,"textinput","yelt_hazard",session)
    autofill_input_choice(all_inputs_csv,30,"textinput","yelt_severity_floor",session)
    autofill_input_choice(all_inputs_csv,31,"textinput","yelt_pgf",session)
    autofill_input_choice(all_inputs_csv,32,"textinput","yelt_pea",session)
    autofill_input_choice(all_inputs_csv,33,"textinput","yelt_drq",session)
    autofill_input_choice(all_inputs_csv,34,"textinput","yelt_number_trial",session)
    autofill_input_choice(all_inputs_csv,35,"textinput","yelt_simulated_losses",session)
    autofill_input_choice(all_inputs_csv,36,"selectinput","yelt_weighting",session)
    autofill_input_choice(all_inputs_csv,37,"textinput","yelt_interpolation_type",session)
    if(is.null(input$yelt_mapping_clymene))
    {
      mapping_clymene_catfile <<- all_inputs_csv[38,2]
    }
    if(is.null(input$yelt_weight_ref))
    {
      weight_referential <<- all_inputs_csv[39,2]
    }
    
    autofill_input_choice(all_inputs_csv,40,"selectinput","suppf_format",session)
    autofill_input_choice(all_inputs_csv,41,"textinput","suppf_correlation",session)
    autofill_input_choice(all_inputs_csv,42,"textinput","suppf_supp_folder",session)

    
  }
  
  autofill_input_choice <- function(template_csv,valuecsv,type,name_widget,session)
  {
   
   value_at_fill <- unlist(template_csv[valuecsv,2])
   if(value_at_fill=="")
   {
     value_at_fill <- NULL
   }
   if(!is.null(value_at_fill))
   {
     if(type=="textinput")
     {

       updateTextInput(session, name_widget, value = value_at_fill)
     }else if(type=="radiogroupbuttons")
     {
       updateRadioGroupButtons(session,name_widget,selected=value_at_fill)
     }else if(type=="checkboxinput")
     {
       if(value_at_fill=="T" | value_at_fill=="TRUE")
       {
         updateCheckboxInput(session,name_widget,value=T)
       }else{
         updateCheckboxInput(session,name_widget,value=F)
       }
     }else if(type=="awesomecheckbox")
     {
       if(value_at_fill=="T" | value_at_fill=="TRUE")
       {
         updateAwesomeCheckbox(session, inputId = name_widget,value = T)
       }else{
         updateAwesomeCheckbox(session, inputId = name_widget,value = F)
       }
     }else if(type=="selectinput")
     {
       updateSelectInput(session, name_widget, label = NULL, choices = NULL,selected = value_at_fill)
     }
   }

  }

  distribution_table_value = reactive({
    options(scipen = 20)
    dtv = as.data.frame(matrix(nrow=4,ncol = 3))
    names(dtv)=c("Model","Fitting Error","Share of losses above PML")
    dtv[,1]= c(0.000000,0.000000,0.000000,0.000000)
    dtv[,2]= c(0.000000,0.000000,0.000000,0.000000)
    dtv[,3]= c(0.000000,0.000000,0.000000,0.000000)
  }) #Check value

  output$distribution_table=renderTable({  #Display
    tableData1$dtv 
  },digits = 7)

  lob_table_value = reactive({
    options(scipen = 20)
    dlv = as.data.frame(matrix(nrow=2,ncol = 6))
    names(dlv)=c("Basis of Lob","Frequency distrib","Frequency mean","r","p")
    dlv[,1]= c(0.000000,0.000000)
    dlv[,2]= c(0.000000,0.000000)
    dlv[,3]= c(0.000000,0.000000)
    dlv[,4]= c(0.000000,0.000000)
    dlv[,5]= c(0.000000,0.000000)
    dlv[,6]= c(0.000000,0.000000)
  }) #Check value
  
  output$lob_table=renderTable({
    tableData2$dlv 
  },digits = 7)
}
#)#END OF SERVER




