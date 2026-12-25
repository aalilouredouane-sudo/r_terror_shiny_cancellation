
# load Clymene referential
print("Load Clymene referential...")

# For AOC : change in clymene reference to avoid crash
Clymene_referential <- read_all_sheets(tmp_clymene_referential, sheet_names = c("ENTITY","NETWORK","BUSINESS_UNIT","LOB","OCCUPANCY","STRUCTURE","GEOCODE_RESOLUTION","COUNTRY","TERROR_FREQ_CORRELATION","YELT_AREA_PROFILE"))

# cleans freq correlation matrix
keep_tmp<-as.logical(Clymene_referential$TERROR_FREQ_CORRELATION[-1,TE_CF_Scope])
header_tmp<-as.character(Clymene_referential$TERROR_FREQ_CORRELATION[1,-c(1:4)])
Clymene_referential$TERROR_FREQ_CORRELATION<-Clymene_referential$TERROR_FREQ_CORRELATION[-1,-c(1:4)]
colnames(Clymene_referential$TERROR_FREQ_CORRELATION)<-header_tmp
Clymene_referential$TERROR_FREQ_CORRELATION<-Clymene_referential$TERROR_FREQ_CORRELATION[keep_tmp,..keep_tmp]
set_colclass(Clymene_referential$TERROR_FREQ_CORRELATION,rep("numeric",ncol(Clymene_referential$TERROR_FREQ_CORRELATION)))
rm(header_tmp,keep_tmp)

elt_list<-list.files(path=expo_data_path,pattern="_ELT_",full.names=TRUE)
tmp2<-strsplit(basename(elt_list),"_",fixed=TRUE)
tmp2<-lapply(tmp2,function(l) c(entity_name=l[2],peril=l[3],currency=l[5],area=gsub(".csv","",l[6])))
tmp2<-data.frame(do.call(rbind,tmp2))
Stoch_loss_tables<-list()

for (elt in elt_list){
  Stoch_loss_tables<-c(Stoch_loss_tables,list(fread(elt)))
}

names(Stoch_loss_tables)<-tmp2$area
# checks no duplicate are present in the ELTs
Stoch_loss_tables<-lapply(Stoch_loss_tables,function(l) {
  l<-l[!is.na(LAT)];
  l<-l[!duplicated(l)];
  
  l_tmp<-setdiff(colnames(l),c(metric_names,metric_names_old))
  l<-l[,..l_tmp,drop=FALSE]
  
  if (!("WEIGHT" %in% colnames(l))){
    l[,WEIGHT:=1]
  }
  
  if (!("PROFILE" %in% colnames(l))){           
    l[,PROFILE:="Neutral"]
  }
  
  return(l);
})
tmp<-lapply(Stoch_loss_tables,function(l) colnames(l))
tmp<-unique(unlist(tmp))
base_names<-c("LAT","LON","TNT","WEIGHT", "PROFILE")
lob_names<-setdiff(tmp,base_names)
segment_names<-strsplit(lob_names,"_",fixed=TRUE)
segment_names<-unique(sapply(segment_names,function(l) paste(l[1],sep="_")))
catfile_segment_granularity<-segment_names
lob_names<-strsplit(lob_names,"_")		
lob_names<-sapply(lob_names,function(l) l[-1])
lob_names<-unique(sapply(lob_names,function(l) paste(l,collapse="_")))
tmp_loss_data<-sort(apply(expand.grid(catfile_segment_granularity,lob_names),1,function(l) paste(l[1],sep="")))
tmp_loss_data<-c(base_names,tmp_loss_data)
path_full_sto_tables<-paste(global_output,"Stochastic_Loss_tables_full_simulation",sep="/")
unlink(path_full_sto_tables,recursive=TRUE)

# save inputted ELTs to ouputs

# For AOC : save inputs Areas
if(id_run == "1.4" | id_run == "1.2" | id_run == "1.3" | id_run == "1.4"){
  link_area <- paste0("/Inputs/Areas/Areas_", id_run, "/")
  path_area <- paste0(global_output,link_area)
  dir.create(path_area,showWarnings=FALSE,recursive=TRUE)
  
  file.copy(from = old_geog_area, to = path_area, recursive=TRUE)
}else{
  if(AOC == "Yes"){
    link_area <- paste0("/Inputs/Areas/Areas_", id_run, "/")
    path_area <- paste0(global_output,link_area)
    dir.create(path_area,showWarnings=FALSE,recursive=TRUE)
    
    file.copy(from = new_geog_area, to = path_area, recursive=TRUE)
  }else{
    link_area <- paste0("/Inputs/Areas/Areas_", id_run, "/")
    path_area <- paste0(global_output,link_area)
    dir.create(path_area,showWarnings=FALSE,recursive=TRUE)
    
    file.copy(from = geog_area, to = path_area, recursive=TRUE)
  }
  
}

# For AOC : save inputs ELT
if(id_run == "Central"){
  path_ELT <-paste0(global_output,"/Inputs/ELT/ELT_Central")
  dir.create(path_ELT,showWarnings=FALSE,recursive=TRUE)
  file.copy(from=expo_data_path,to=path_ELT,recursive=TRUE)
}else{
  path_ELT <-paste0(global_output,"/Inputs/ELT/ELT_", id_run)
  dir.create(path_ELT,showWarnings=FALSE,recursive=TRUE)
  file.copy(from=expo_data_path,to=path_ELT,recursive=TRUE)
}

Clymene_referential <<- Clymene_referential
Stoch_loss_tables <<- Stoch_loss_tables

#Read AREA csv files, useful if weighted maps option is used.

# For AOC : AREA creation for Step 2 (old weights new maps)
if (id_run == "2" & peril_type == "TE"){
  
  old_tmp_csv <- list.files(old_geog_area,pattern=".csv",full.names=TRUE)
  old_tmp_csv <- grep("YELT_areas_allocation.csv",old_tmp_csv,value=TRUE,invert=TRUE)
  
  old_AREA <- list()
  
  for (tmp in old_tmp_csv){
    tmp           <- read.csv(tmp,header=TRUE,row.names=1,stringsAsFactors=FALSE)
    colnames(tmp) <- toupper(colnames(tmp))
    tmp           <- data.table(tmp)
    
    old_AREA <- c(old_AREA,list(tmp))
  }
  
  names(old_AREA) <- gsub(".csv","",basename(old_tmp_csv))
  
  old_AREA <<- old_AREA
  
  new_tmp_csv <- list.files(new_geog_area,pattern=".csv",full.names=TRUE)
  new_tmp_csv <- grep("YELT_areas_allocation.csv",new_tmp_csv,value=TRUE,invert=TRUE)
  
  new_AREA <- list()
  
  for (tmp in new_tmp_csv){
    tmp           <- read.csv(tmp,header=TRUE,row.names=1,stringsAsFactors=FALSE)
    colnames(tmp) <- toupper(colnames(tmp))
    tmp           <- data.table(tmp)
    
    new_AREA <- c(new_AREA,list(tmp))
  }
  
  names(new_AREA) <- gsub(".csv","",basename(new_tmp_csv))
  
  new_AREA <<- new_AREA
  
  AREA <- new_maps_old_weight(old_AREA, new_AREA)
  
  AREA <<- AREA

}else{
  tmp_csv <- list.files(geog_area,pattern=".csv",full.names=TRUE)
  tmp_csv <- grep("YELT_areas_allocation.csv",tmp_csv,value=TRUE,invert=TRUE)
  
  AREA<-list()
  
  for (tmp in tmp_csv){
    tmp<-read.csv(tmp,header=TRUE,row.names=1,stringsAsFactors=FALSE)
    colnames(tmp)<-toupper(colnames(tmp))
    tmp<-data.table(tmp)
    
    AREA <- c(AREA,list(tmp))
  }
  names(AREA) <- gsub(".csv","",basename(tmp_csv))
  AREA <<- AREA
}

