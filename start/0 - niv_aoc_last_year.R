
print("NIV computation for FY N-1")

tmp <- list.files(path=paste0(AOC_folder, "/old_rdata/"),pattern="Model_inputs_ready.RData",full.names=TRUE)
load(tmp)

# Loading Clymeen referential
{
  source(paste0(app_dir,"/start/0 - functions_vulnerability.R"))
  source(paste0(app_dir,"/start/0 - functions_load_gross_clymene_exposure.R"))
  source(paste0(app_dir,"/elt/2 - advance_inputs.R"))
  
  Clymene_referential <- ""
  
  if(Clymene_referential == ""){
    Clymene_referential  <- paste0(app_dir,"/www/N_1_CLYMENE_REFERENCE_TABLES.xlsx")
    internal_referential <- "Internal referential"
  }else{
    internal_referential <- basename(Clymene_referential)
  }
  
  if(!exists("Clymene_referential"))
  {
    Clymene_referential <- input$start_local_mode_ref$datapath
  }
  
  if (!exists("peril")){
    if (peril_type == "TE"){
      peril <<- "TE"	
    }else{
      peril <<- "CF"	
    }
  }
  
  # read exposure data
  perilsParents      <- perils_parents(peril)
  perilsEnfants      <- perils_enfants(peril)
  perilAvecParents   <- ajout_perils_parents(peril)
  perilAvecEnfants   <- ajout_perils_enfants(peril)
  perilsParentsID    <- nomenclature_peril(perilsParents)
  perilsEnfantsID    <- nomenclature_peril(perilsEnfants)
  perilAvecParentsID <- nomenclature_peril(perilAvecParents)
  perilAvecEnfantsID <- nomenclature_peril(perilAvecEnfants)
  
  # Get clymene peril ID for the run
  PERIL_ID <- unique(c(perilAvecParentsID,perilAvecEnfantsID))

  # load Clymene referential
  Clymene_referential <- read_all_sheets(Clymene_referential,sheet_names=c("ENTITY","NETWORK","BUSINESS_UNIT","LOB","OCCUPANCY","STRUCTURE","GEOCODE_RESOLUTION","COUNTRY","TERROR_FREQ_CORRELATION","YELT_AREA_PROFILE"))
  
  # cleans freq correlation matrix
  keep_tmp    <- as.logical(Clymene_referential$TERROR_FREQ_CORRELATION[-1,TE_CF_Scope])
  header_tmp  <- as.character(Clymene_referential$TERROR_FREQ_CORRELATION[1,-c(1:4)])
  
  Clymene_referential$TERROR_FREQ_CORRELATION           <- Clymene_referential$TERROR_FREQ_CORRELATION[-1,-c(1:4)]
  colnames(Clymene_referential$TERROR_FREQ_CORRELATION) <- header_tmp
  Clymene_referential$TERROR_FREQ_CORRELATION           <- Clymene_referential$TERROR_FREQ_CORRELATION[keep_tmp,..keep_tmp]
  
  set_colclass(Clymene_referential$TERROR_FREQ_CORRELATION,rep("numeric",ncol(Clymene_referential$TERROR_FREQ_CORRELATION)))
  
  rm(header_tmp,keep_tmp)
  
  mapping_geocoding <- Clymene_referential$GEOCODE_RESOLUTION[,.(GeocodeLevelTypeId=ID,RESOLUTION=GEOCODE.RESOLUTION,GEOCODING=GRM_TE_CF_GEOCODING)]
  
  PTF$SITE[,c("GEOCODING","RESOLUTION"):=list(NULL,NULL)]
  PTF$SITE <- PTF$SITE[,] %>% merge(mapping_geocoding,by="GeocodeLevelTypeId")
  rm(mapping_geocoding)
}


# Macro LoBs (typically MOTOR) that are unselected for the run are removed from PTF$SITE at this stage.
mapping_LOBS   <- Clymene_referential$LOB
tmp_indice_lob <- mapping_LOBS[match(PTF$SITE$LobTypeId,mapping_LOBS$ID),5]
PTF$SITE       <- PTF$SITE[unlist(tmp_indice_lob),]

rm(tmp_indice_lob)

# Multisite non-degrouped policies are modified within PTF$SITE at this stage 
PTF$SITE[MULTISITE==TRUE,c("Longitude","Latitude"):=list(NA,NA)]

# Sites with unfit geocoding resolution are modified from PTF$SITE at this stage 
PTF$SITE <- PTF$SITE[GEOCODING==TRUE,]

# cleans variables that are not further usefull, restrict to sites that will be modelled only
PTF$SITE[,c("GEOCODING","RESOLUTION","MULTISITE","Country","Occupancy","Client_name"):=NULL]
PTF <- restrict_exposure(PTF,PTF,with_Id=TRUE)

laminC      <- list()
lamaxC      <- list()
lominC      <- list()
lomaxC      <- list()
tmp_grid_sp <- list()

# AREA construction with old Areas

tmp_area <- list()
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

AREA_old <- AREA_old

rm(tmp_csv, tmp)

# Build AREA grid            
for(i in seq(1,length(AREA_old))){
  
  area = AREA_old[[i]]
  
  if(dim(area)[2] == 4){
    # works with the pre-defined coordinates for AREA_old aka true maps
    
    min_lon = min(area$LON)
    max_lon = max(area$LON)
    min_lat = min(area$LAT)
    max_lat = max(area$LAT)
    
    tmp_area[[i]] <- data.frame(LAT = c(min_lat,max_lat), LON = c(min_lon,max_lon))
    rownames(tmp_area[[i]]) <- c("min","max")
    laminC[[i]] <- latAtDistance(lat1=min(area$LAT),long1=min(area$LON),long2=min(area$LON),d=Epicenter_impact,direction=1)
    lamaxC[[i]] <- latAtDistance(lat1=max(area$LAT),long1=min(area$LON),long2=min(area$LON),d=Epicenter_impact,direction=-1)
    lominC[[i]] <- longAtDistance(lat1=min(area$LAT),long1=min(area$LON),lat2=min(area$LAT),d=Epicenter_impact,direction=1)
    lomaxC[[i]] <- longAtDistance(lat1=min(area$LAT),long1=max(area$LON),lat2=min(area$LAT),d=Epicenter_impact,direction=-1)
    
    #grid definition
    tmp_grid_sp[[i]] <- list(as.data.table(area[,1:4]))
    
  }else{
    # works with the rectangular AREA aka square grids
    
    dist_y <- earth.dist(area$LAT[1], area$LON[1], area$LAT[2], area$LON[1])
    dist_x <- earth.dist(area$LAT[2], area$LON[1], area$LAT[2], area$LON[2])           
    
    if (Conflagration_peril==2 | (dist_y==0 & dist_x==0)){
      
      if (dist_y!=0 | dist_x!=0){ # if not reduced to 1 point, force it.
        
        area$LAT[1]<- (area$LAT[1]+area$LAT[2])/2
        area$LAT[2]<-          area$LAT[1]
        
        area$LON[1]<- (area$LON[1]+area$LON[2])/2
        area$LON[2]<- area$LON[1]
        
      }
      
      # in that case, distance are zero meaning 1 single point (site geocenter) is provided.
      # point is extended into a sqquare area of size given as per user input 
      # rest of the square area grid preparation methodology is identical, except  
      
      area_tmp<-area
      
      area_tmp$LAT[1]<- latAtDistance(lat1=area$LAT[1],long1=area$LON[1],long2=area$LON[1],d=industrial_site_range/2,direction=1)
      area_tmp$LAT[2]<- latAtDistance(lat1=area_tmp$LAT[1],long1=area$LON[1],long2=area$LON[1],d=industrial_site_range,direction=-1)
      area_tmp$LON[1]<- longAtDistance(lat1=area_tmp$LAT[1],long1=area$LON[1],lat2=area_tmp$LAT[1],d=industrial_site_range/2,direction=1)
      area_tmp$LON[2]<- longAtDistance(lat1=area_tmp$LAT[1],long1=area_tmp$LON[1],lat2=area_tmp$LAT[1],d=industrial_site_range,direction=-1)
      
      dist_y <- dist.approx(area_tmp$LON[1], area_tmp$LAT[1], area_tmp$LON[2], area_tmp$LAT[1])
      dist_x <- dist.approx(area_tmp$LON[1], area_tmp$LAT[1], area_tmp$LON[1], area_tmp$LAT[2])
      
      area<-area_tmp
      
    }else{
      
    }
    
    laminC[[i]] <- latAtDistance(lat1=area$LAT[1],long1=area$LON[1],long2=area$LON[1],d=Epicenter_impact,direction=1)
    lamaxC[[i]] <- latAtDistance(lat1=area$LAT[2],long1=area$LON[1],long2=area$LON[1],d=Epicenter_impact,direction=-1)
    lominC[[i]] <- longAtDistance(lat1=area$LAT[1],long1=area$LON[1],lat2=area$LAT[1],d=Epicenter_impact,direction=1)
    lomaxC[[i]] <- longAtDistance(lat1=area$LAT[1],long1=area$LON[2],lat2=area$LAT[1],d=Epicenter_impact,direction=-1)
    
    tmp_area[[i]] <- area
    rownames(tmp_area[[i]]) <- c("min","max")
    
    #grid definition
    tmp_grid_sp[[i]] <- data.table()
  }
}

names(tmp_area) <- names(AREA_old)
AREA_extend     <- tmp_area

rm(tmp_area)

extendgrid <- data.table(1:length(AREA_extend), unlist(laminC), unlist(lamaxC), unlist(lominC), unlist(lomaxC))
extendgrid <- dcast(melt(extendgrid, id.vars = "V1"), variable ~ V1)
extendgrid <- as.list(extendgrid)
extendgrid <- list.remove(extendgrid,'variable')


# Clymene 2.0 Exposures              
sitesExposition <- function(x){
  PTF$SITE[Latitude>x[1] & Latitude<x[2] & Longitude>x[3] & Longitude<x[4],]
}

sites_exposed <- lapply(extendgrid,function(x){sitesExposition(x)})
names(sites_exposed)<-names(AREA_extend)

l <- 0 

for (grid in names(sites_exposed)){
  l <- l + sum(sites_exposed[[grid]]$NIV)  
}

results_niv$step0    <- c(sum(PTF$SITE$NIV), l)
results_niv$step0bis <- results_niv$step0
results_niv          <<- results_niv
