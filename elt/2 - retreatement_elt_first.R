if(expo_pretreatment==-1)
{
  tmp<-list.files(path=expo_data_path,pattern="Model_inputs_ready.RData",full.names=TRUE)
  load(tmp)

  path_expo <-paste0(global_output,"/Inputs/Exposures")
  dir.create(path_expo,showWarnings=FALSE,recursive=TRUE)
  
  file.copy(from=tmp,to=paste(path_expo,"/",paste(entity_name,peril_type,"Model_inputs_ready.RData",sep="_"),sep=""),overwrite=TRUE)		
  
  #Load peril_id for the analysis
  # defines main peril code

  if (!exists("peril")){
    if (peril_type=="TE"){
      peril<<-"TE"	
    }else{
      peril<<-"CF"	
    }
  }
  
  # read exposure data
  perilsParents <- perils_parents(peril)
  perilsEnfants <- perils_enfants(peril)
  perilAvecParents <- ajout_perils_parents(peril)
  perilAvecEnfants <- ajout_perils_enfants(peril)
  perilsParentsID <- nomenclature_peril(perilsParents)
  perilsEnfantsID <- nomenclature_peril(perilsEnfants)
  perilAvecParentsID <- nomenclature_peril(perilAvecParents)
  perilAvecEnfantsID <- nomenclature_peril(perilAvecEnfants)
  
  # Get clymene peril ID for the run
  PERIL_ID<<-unique(c(perilAvecParentsID,perilAvecEnfantsID))
  
  # load Clymene referential
  print("Load Clymene referential...")
  
  # For AOC : change in the file/folder to avoid crash
  Clymene_referential <<- read_all_sheets(tmp_clymene_referential, sheet_names = c("ENTITY","NETWORK","BUSINESS_UNIT","LOB","OCCUPANCY","STRUCTURE","GEOCODE_RESOLUTION","COUNTRY","TERROR_FREQ_CORRELATION","YELT_AREA_PROFILE"))
  
  # cleans freq correlation matrix
  keep_tmp<-as.logical(Clymene_referential$TERROR_FREQ_CORRELATION[-1,TE_CF_Scope])
  header_tmp<-as.character(Clymene_referential$TERROR_FREQ_CORRELATION[1,-c(1:4)])
  Clymene_referential$TERROR_FREQ_CORRELATION<-Clymene_referential$TERROR_FREQ_CORRELATION[-1,-c(1:4)]
  colnames(Clymene_referential$TERROR_FREQ_CORRELATION)<-header_tmp
  Clymene_referential$TERROR_FREQ_CORRELATION<-Clymene_referential$TERROR_FREQ_CORRELATION[keep_tmp,..keep_tmp]
  set_colclass(Clymene_referential$TERROR_FREQ_CORRELATION,rep("numeric",ncol(Clymene_referential$TERROR_FREQ_CORRELATION)))
  rm(header_tmp,keep_tmp)
  
  # prepare mappings
  if(peril_type=="TE"){
    mapping_structure<-Clymene_referential$STRUCTURE[,.(ID,GRM_TE_CF_STRUCTURE)]
  }else{
    mapping_structure<-Clymene_referential$STRUCTURE[,.(ID,GRM_TE_CF_STRUCTURE_old)]
  }
  mapping_LOBS <- Clymene_referential$LOB
  
  mapping_geocoding<-Clymene_referential$GEOCODE_RESOLUTION[,.(GeocodeLevelTypeId=ID,RESOLUTION=GEOCODE.RESOLUTION,GEOCODING=GRM_TE_CF_GEOCODING)]
  PTF$SITE[,c("GEOCODING","RESOLUTION"):=list(NULL,NULL)]
  PTF$SITE<-PTF$SITE[,] %>% merge(mapping_geocoding,by="GeocodeLevelTypeId")
  rm(mapping_geocoding)
  
  tmp_STRUCTURE_NAME <- PTF$SITE$StructureTypeId
  tmp_STRUCTURE_NAME <- mapping_structure[match(tmp_STRUCTURE_NAME,mapping_structure$ID),2]
  PTF$SITE$STRUCTURE_NAME <- tmp_STRUCTURE_NAME
  PTF <<- PTF
  rm(tmp_STRUCTURE_NAME)
}

# For AOC : adding the AREA creation for AoC steps
if(AOC == "Yes"){
  
  if(id_run == "1.1 and Central"){
    
    # For AOC : For Step 1.1 when the boolean is equal to 1, AREA is created by merging old and new maps (if change)
    AREA_old <- list()
    
    tmp_csv <- list.files(old_geog_area,pattern=".csv",full.names=TRUE)
    tmp_csv <- grep("YELT_areas_allocation.csv",tmp_csv,value=TRUE,invert=TRUE)
    
    for (tmp in tmp_csv){
      tmp           <- read.csv(tmp,header=TRUE,row.names=1,stringsAsFactors=FALSE)
      colnames(tmp) <- toupper(colnames(tmp))
      tmp           <- data.table(tmp)
      
      AREA_old <- c(AREA_old,list(tmp))
    }
    
    names(AREA_old) <- gsub(".csv","",basename(tmp_csv))
    
    AREA_old <<- AREA_old
    
    rm(tmp_csv, tmp)
    
    AREA_new<-list()
    
    tmp_csv <- list.files(new_geog_area,pattern=".csv",full.names=TRUE)
    tmp_csv <- grep("YELT_areas_allocation.csv",tmp_csv,value=TRUE,invert=TRUE)
    
    for (tmp in tmp_csv){
      tmp           <- read.csv(tmp,header=TRUE,row.names=1,stringsAsFactors=FALSE)
      colnames(tmp) <- toupper(colnames(tmp))
      tmp           <- data.table(tmp)
      
      AREA_new <- c(AREA_new,list(tmp))
    }
    
    names(AREA_new) <- gsub(".csv","",basename(tmp_csv))
    
    AREA_new <<- AREA_new
    
    AREA <<- suppress_doublon_AREA(AREA_old, AREA_new)
    
    rm(tmp, tmp_csv)
    
    print("ARA CREATED")
    
  }else{
    
    if(id_run == "1.4 and Central"){
      
      # For AOC : For Step 1.4 when the boolean 1.1 is equal to 0, AREA is created by merging old and new maps (if change)
      
      AREA_old <- list()
      
      tmp_csv <- list.files(old_geog_area,pattern=".csv",full.names=TRUE)
      tmp_csv <- grep("YELT_areas_allocation.csv",tmp_csv,value=TRUE,invert=TRUE)
      
      for (tmp in tmp_csv){
        tmp           <- read.csv(tmp,header=TRUE,row.names=1,stringsAsFactors=FALSE)
        colnames(tmp) <- toupper(colnames(tmp))
        tmp           <- data.table(tmp)
        
        AREA_old <- c(AREA_old,list(tmp))
      }
      
      names(AREA_old) <- gsub(".csv","",basename(tmp_csv))
      
      AREA_old <<- AREA_old
      
      rm(tmp_csv, tmp)
      
      AREA_new <- list()
      
      tmp_csv <- list.files(new_geog_area,pattern=".csv",full.names=TRUE)
      tmp_csv <- grep("YELT_areas_allocation.csv",tmp_csv,value=TRUE,invert=TRUE)
      
      for (tmp in tmp_csv){
        tmp           <- read.csv(tmp,header=TRUE,row.names=1,stringsAsFactors=FALSE)
        colnames(tmp) <- toupper(colnames(tmp))
        tmp           <- data.table(tmp)
        
        AREA_new <- c(AREA_new,list(tmp))
      }
      
      names(AREA_new) <- gsub(".csv","",basename(tmp_csv))
      
      AREA_new <<- AREA_new
      
      AREA <<- suppress_doublon_AREA(AREA_old, AREA_new)
      
      rm(tmp, tmp_csv)
      
      print("ARA CREATED")
      
    }else{
      
      # For AOC : AREA creation for other case
      tmp_csv <- list.files(geog_area,pattern=".csv",full.names=TRUE)
      tmp_csv <- grep("YELT_areas_allocation.csv",tmp_csv,value=TRUE,invert=TRUE)
      
      AREA<-list()
      
      for (tmp in tmp_csv){
        tmp           <- read.csv(tmp,header=TRUE,row.names=1,stringsAsFactors=FALSE)
        colnames(tmp) <- toupper(colnames(tmp))
        tmp           <- data.table(tmp)
        
        AREA <- c(AREA,list(tmp))
      }
      
      names(AREA) <- gsub(".csv","",basename(tmp_csv))
      
      AREA <<- AREA
      
      print("ARA CREATED") 
    }
  }
  
  rm(tmp,tmp_csv)
  
  # save inputs to the right place
  
  # For AOC : save Inputs 
  if(id_run == "1.1 and Central" | id_run == "1.4 and Central"){
    link_area <- paste0("/Inputs/Areas/Areas_", ifelse(id_run == "1.1 and Central","1.1", "1.4"), "/")
    path_area <- paste0(global_output,link_area)
    dir.create(path_area,showWarnings=FALSE,recursive=TRUE)
    
    # area 1.1 or 1.4
    file.copy(from = old_geog_area, to = path_area, recursive=TRUE)
    
    link_area <- paste0("/Inputs/Areas/Areas_Central/")
    path_area <- paste0(global_output,link_area)
    dir.create(path_area,showWarnings=FALSE,recursive=TRUE)
    
    # area Central
    file.copy(from = new_geog_area, to = path_area, recursive=TRUE)
    
    link_area <- paste0("/Inputs/Areas/Areas_1.2/")
    path_area <- paste0(global_output,link_area)
    dir.create(path_area,showWarnings=FALSE,recursive=TRUE)
    
    # area 1.2
    file.copy(from=old_geog_area,to=path_area,recursive=TRUE)
    
    link_area <- paste0("/Inputs/Areas/Areas_1.3/")
    path_area <- paste0(global_output,link_area)
    dir.create(path_area,showWarnings=FALSE,recursive=TRUE)
    
    # area 1.3
    file.copy(from=old_geog_area,to=path_area,recursive=TRUE)
    
    link_area <- paste0("/Inputs/Areas/Areas_1.4/")
    path_area <- paste0(global_output,link_area)
    dir.create(path_area,showWarnings=FALSE,recursive=TRUE)
    
    # area 1.4
    file.copy(from=old_geog_area,to=path_area,recursive=TRUE)
  }else{
    if(step_1.2==0){
      link_area <- paste0("/Inputs/Areas/Areas_1.2/")
      path_area <- paste0(global_output,link_area)
      dir.create(path_area,showWarnings=FALSE,recursive=TRUE)
      
      # area
      file.copy(from=old_geog_area,to=path_area,recursive=TRUE)
    }
    if(step_1.3==0){
      link_area <- paste0("/Inputs/Areas/Areas_1.3/")
      path_area <- paste0(global_output,link_area)
      dir.create(path_area,showWarnings=FALSE,recursive=TRUE)
      
      # area
      file.copy(from=old_geog_area,to=path_area,recursive=TRUE)
    }
    
    link_area <- paste0("/Inputs/Areas/Areas_", id_run, "/")
    path_area <- paste0(global_output,link_area)
    dir.create(path_area,showWarnings=FALSE,recursive=TRUE)
    
    # area
    file.copy(from=geog_area,to=path_area,recursive=TRUE)
  }

  print("E_load_targetted_zones_inputs executed")
  
}else{
  
  # For AOC : AREA creation for no AoC Run
  tmp_csv <- list.files(geog_area,pattern=".csv",full.names=TRUE)
  tmp_csv <- grep("YELT_areas_allocation.csv",tmp_csv,value=TRUE,invert=TRUE)
  
  AREA <- list()
  
  for (tmp in tmp_csv){
    tmp           <- read.csv(tmp,header=TRUE,row.names=1,stringsAsFactors=FALSE)
    colnames(tmp) <- toupper(colnames(tmp))
    tmp           <- data.table(tmp)
    
    AREA <- c(AREA,list(tmp))
  }
  
  names(AREA) <- gsub(".csv","",basename(tmp_csv))
  
  AREA <<- AREA
  
  print("ARA CREATED")
  
  rm(tmp,tmp_csv)
  
  # save inputs to the right place
  
  link_area <- "/Inputs/Areas/Areas_Central"
  path_area <- paste0(global_output,link_area)
  dir.create(path_area,showWarnings=FALSE,recursive=TRUE)
  
  # area
  file.copy(from = geog_area, to = path_area, recursive=TRUE)	
  
  print("E_load_targetted_zones_inputs executed")
}

