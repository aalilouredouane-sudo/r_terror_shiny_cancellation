print("Inputs load and retreatment...")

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

  
  tmp<-list.files(path=expo_data_path,pattern="Model_inputs_ready.RData",full.names=TRUE)
  load(tmp)
  # load Clymene referential
  print("Load Clymene referential...")
  
  # For AOC : change in the file/folder to avoid crash
  Clymene_referential <<- read_all_sheets(Clymene_referential, sheet_names = c("ENTITY","NETWORK","BUSINESS_UNIT","LOB","OCCUPANCY","STRUCTURE","GEOCODE_RESOLUTION","COUNTRY","TERROR_FREQ_CORRELATION","YELT_AREA_PROFILE"))
  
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
  
  
  #--------------------------------------------area read and retreatment------------------------------  
  tmp_csv <- list.files(area_data_path,pattern=".csv",full.names=TRUE)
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
  
  
  
  rm(tmp,tmp_csv)
  
  # save inputs to the right place
  
  link_area <- "/Inputs/Areas"
  path_area <- paste0(global_output,link_area)
  dir.create(path_area,showWarnings=FALSE,recursive=TRUE)
  
  # area
  file.copy(from = area_data_path, to = path_area, recursive=TRUE)  
  
#--------------------------------------------ELT read and retreatment------------------------------  
  
  
#   elt_list<-list.files(path=ELT_data_path,".csv",full.names=TRUE)
#   
#   if(peril=="TE"){
#     
#     #Weighted ELTs named differently than ELTs
#     tmp2 <- data.frame(area=unlist(strsplit(basename(elt_list),".csv",fixed=TRUE)))
#     
#   }else{
#     
#     tmp2<-strsplit(basename(elt_list),"_",fixed=TRUE)
#     tmp2<-lapply(tmp2,function(l) c(entity_name=l[2],peril=l[3],currency=l[5],area=gsub(".csv","",l[6])))
#     tmp2<-data.frame(do.call(rbind,tmp2))
#     
#   }
#                  
#                  
#             
#   Stoch_loss_tables<-list()
#   
#   for (elt in elt_list){
#     Stoch_loss_tables<-c(Stoch_loss_tables,list(fread(elt)))
#   }
#   
#   names(Stoch_loss_tables)<-tmp2$area
#   
#   # checks no duplicate are present in the ELTs
#   Stoch_loss_tables<-lapply(Stoch_loss_tables,function(l) {
#     l<-l[!is.na(LAT)];
#     l<-l[!duplicated(l)];
#     
#     l_tmp<-setdiff(colnames(l),c(metric_names,metric_names_old))
#     l<-l[,..l_tmp,drop=FALSE]
#     
#     return(l);
#   })
#   
#   
#   
# # For AOC : adding the AREA creation for AoC steps
