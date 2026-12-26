
if(!exposure_mapping_complete){
  
  print("Reading files and checking mapping completness...")
  
  # read SEGMENT, STEC_LOB and MULTISITE mapping data
  tmp_PTF<-NULL
  tmp_csv<-list.files(mapping_data_path,  # headless: was paste(expo_data_path,"/Segment_and_STEC_LoBs_mapping_r/",sep="")
                    pattern="Full_exposed_sites_list_for_segment_and_STEC_lob_mapping_*",full.names=TRUE)
  
  for (tmp in tmp_csv){
    if (is.null(tmp_PTF)){
      tmp_PTF<-fread(tmp,integer64="character")
    }else{
      tmp_PTF<-rbind(tmp_PTF,fread(tmp))
    }
  }
  
  # test for SEGMENT and STEC_LOB completness
  exposure_mapping_read <<- ! (any( tmp_PTF$SEGMENT=="") | any( tmp_PTF$STEC_LOB=="") | any(is.na(tmp_PTF$SEGMENT)) | any(is.na(tmp_PTF$STEC_LOB)) | any( tmp_PTF$MULTISITE=="") | any(is.na(tmp_PTF$MULTISITE)) )
  print(paste("Mapping complete:",exposure_mapping_complete),sep=" ")
  
  if (exposure_mapping_read==TRUE){
    
    print("Processing user mapping...")
    # save.image(file="mapping_data.RData")	
    
    # removes any underscore sign from segment filed, as it is used a filed delimitator to reckon segment in the YELT part.
    print("Merging STEC_LOB, SEGMENT and MULTISITE data with Clymene exposures...")
    tmp_PTF$SEGMENT<-gsub("_","",tmp_PTF$SEGMENT)
    tmp_PTF$SEGMENT<-gsub(" ","",tmp_PTF$SEGMENT)
    tmp_PTF$STEC_LOB<-gsub(" ",".",tmp_PTF$STEC_LOB)
    
    # simplify tmp_PTF by SITE_ID and merge tmp_PTF SEGMENT, STEC_LOB and VALUE back to PTF$o_site table
    PTF$SITE<- PTF$SITE[,c("SEGMENT","STEC_LOB","MULTISITE"):=list(NULL,NULL,NULL)]
    
    if(class(PTF$SITE$Id)!=class(tmp_PTF$Id)){
      tmp_PTF$Id <- as.numeric(tmp_PTF$Id)
    }
    PTF$SITE<-merge(x=PTF$SITE,y=tmp_PTF[,.(Id,SEGMENT,STEC_LOB,MULTISITE)],by="Id")
    rm(tmp_PTF)
    gc()
    
    # Prepare mapping of Clymene LoB to keep for the modelling
    mapping_LOBS <- Clymene_referential$LOB
    PTF$SITE$LobTypeId<-PTF$CONTRACT[match(PTF$SITE$ContractId, PTF$CONTRACT$Id)]$LobTypeId
    
    # map Clymene structure against model vulnerability curves
    if(peril_type=="TE"){
      mapping_structure<-Clymene_referential$STRUCTURE[,.(ID,GRM_TE_CF_STRUCTURE)]
    }else{
      mapping_structure<-Clymene_referential$STRUCTURE[,.(ID,GRM_TE_CF_STRUCTURE_old)]
    }
    tmp_STRUCTURE_NAME <- PTF$SITE$StructureTypeId
    tmp_STRUCTURE_NAME <- mapping_structure[match(tmp_STRUCTURE_NAME,mapping_structure$ID),2]
    PTF$SITE$STRUCTURE_NAME <- tmp_STRUCTURE_NAME
    rm(tmp_STRUCTURE_NAME)
    
    # map GeocodeLevelTypeId against clymene geocoding factors and user selection
    mapping_geocoding<-Clymene_referential$GEOCODE_RESOLUTION[,.(GeocodeLevelTypeId=ID,RESOLUTION=GEOCODE.RESOLUTION,GEOCODING=GRM_TE_CF_GEOCODING)]
    PTF$SITE[,RESOLUTION:=NULL]
    PTF$SITE<-PTF$SITE[,] %>% merge(mapping_geocoding,by="GeocodeLevelTypeId")
    rm(mapping_geocoding)
    
    # now delete unnecessary columns from PTF$SITE	
    PTF$SITE<-PTF$SITE[,-c("OccupancyTypeId","CountryId")]
    #		PTF$SITE<-PTF$SITE[,-c("OccupancyTypeId","CountryId","TIV","LayerOriginalId","OriginalId","OriginalName")]
    
    path_expo <-paste0(global_output,"/Inputs/Exposures")
    dir.create(path_expo,showWarnings=FALSE,recursive=TRUE)
    
    save(PTF,file=paste(path_expo,"/",paste(entity_name,peril_type,"Model_inputs_ready.RData",sep="_"),sep=""),compress="gzip")		
    
    print("E_load_exposure_data_2 executed")
   
    exposure_mapping_complete<<-TRUE
    print(paste("exposure_mapping_complete = ",exposure_mapping_complete,sep=""))
    
  }else{
    stop("Mapping uncomplete")
  }
}






