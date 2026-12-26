# yelt_run <- function(geog_area,global_output,enable_weights,DQR_factor,app_dir,YELT_trial_full_size,weight_referential)
# {
source(paste0(app_dir,"/yelt/3 - yelt_functions.R"))
area_allocation<-list.files(path=geog_area,pattern="YELT_areas_allocation.csv",full.names=TRUE)
area_allocation<-read.csv(area_allocation,stringsAsFactors=FALSE,header=FALSE)
cities_referential <- fread(paste0(app_dir,"/www/Referentiel_villes_osm.csv"))

if(weight_referential==""){
  weight_referential<-paste0(app_dir,"/www/WEIGHTS_DISTRIBUTION.xlsx")
  
}else{
  #dir.create(paste0(global_output,"/Inputs/"),showWarnings=FALSE,recursive=TRUE)
  file.copy(from=weight_referential,to=paste0(global_output,"/Inputs/",basename(weight_referential)),recursive=FALSE)
  
}
weight_referential <-  read_all_sheets(weight_referential)
weight_referential$CLASSES_mapping$class <- str_replace_all(weight_referential$CLASSES_mapping$class,pattern = " ",replacement = ".")
weights_classes <- weight_referential$CLASSES_mapping$class

zone_freq<-as.character(area_allocation[1,-1])
area_allocation<-area_allocation[-1,,drop=FALSE]
sev_type <- as.character(area_allocation[2,-1])
area_allocation<-area_allocation[-2,,drop=FALSE]
tmp<-list(RunID=as.character(area_allocation[-1,1]),Areas=as.character(area_allocation[1,-1]))
area_allocation<-area_allocation[-1,-1,drop=FALSE]
dimnames(area_allocation)<-tmp
area_allocation<-apply(area_allocation,c(1,2),as.numeric)
#str(area_allocation)

area_program<-list()                     

for (run in 1:nrow(area_allocation)){
  area_program_tmp<-list()
  for (zone in unique(zone_freq)){
    # retrieves country's modelled areas
    l_tmp<-zone_freq==zone
    area_tmp<-area_allocation[run,l_tmp,drop=FALSE]
    sev_type_tmp <- sev_type[l_tmp]
    names(sev_type_tmp) <- colnames(area_tmp)
    # builds country's YELT sensitivity program
    tmp<-cumsum(as.numeric(area_tmp))
    l_tmp<-rep(FALSE,length(tmp))
    tmp2<-table(tmp)>1
    for (i in 1:length(tmp2)){
      cut_area<-names(tmp2)[i]     
      if (cut_area!="0"){                                  
        l_tmp[MatchPersoFunction(as.numeric(cut_area),tmp)]<-TRUE
      }
    }
    tmp<-list(list(zones=c(0,tmp[l_tmp]),zones_names=colnames(area_tmp)[l_tmp],zone_sev_type=sev_type_tmp[l_tmp]))
    area_program_tmp<-c(area_program_tmp,tmp)
  }
  
  names(area_program_tmp)<-unique(zone_freq)
  area_program_tmp<-list(area_program_tmp)
  area_program<-c(area_program,area_program_tmp)
}             
names(area_program)<-paste("RunID",rownames(area_allocation),sep="_")

# For AOC : saving inputs parameter 
if(AOC == "Yes"){
  if(id_run == "1.1"){
    Input_parameters_1.1$VALUE[25] <- length(area_program)
  }
  if(id_run == "1.2"){
    Input_parameters_1.2$VALUE[25] <- length(area_program)
  }
  if(id_run == "1.3"){
    Input_parameters_1.3$VALUE[25] <- length(area_program)
  }
  if(id_run == "1.4"){
    Input_parameters_1.4$VALUE[25] <- length(area_program)
  }
  if(id_run == "2"){
    Input_parameters_2$VALUE[25] <- length(area_program)
  }
  if(id_run == "3"){
    Input_parameters_3$VALUE[25] <- length(area_program)
  }
  if(id_run == "4"){
    Input_parameters_4$VALUE[25] <- length(area_program)
  }
  if(id_run == "5"){
    Input_parameters_5$VALUE[25] <- length(area_program)
  }
  if(id_run == "6"){
    Input_parameters_6$VALUE[25] <- length(area_program)
  }
  if(id_run == "7"){
    Input_parameters_7$VALUE[25] <- length(area_program)
  }
  if(id_run == "Central"){
    Input_parameters$VALUE[25] <- length(area_program)
  }
  
}else{
  Input_parameters$VALUE[25] <- length(area_program)
}

# declare constants
N_trials<-c(seq(1000,9000,by=1000),seq(10000,90000,10000),seq(100000,900000,100000),seq(1000000,5000000,500000))
N_trials<-unique(pmin(N_trials,YELT_trial_full_size))
RP2<-c(2,3,5,7,10,11,13,14,17,20,25,33,50,100,111,125,143,167,200,250,333,500,1000,2000)
RP<-c(2,5,10,20,25,50,100,200,500,1000)	

# For AOC : only write it for Central step
if(id_run == "Central"){
  path_full_YELT<-paste(global_output,paste0("YELT/YELT_",id_run,"/YELT_full_size/Macro_Zones"),sep="/")
  unlink(path_full_YELT,recursive=TRUE)
  dir.create(path_full_YELT,showWarnings=FALSE,recursive=TRUE)
  path_full_YELT<-paste(global_output,paste0("YELT/YELT_",id_run,"/YELT_full_size"),sep="/")
}

# For AOC : change in the path to include AOC
path_dwzd_YELT<-paste(global_output,paste0("YELT/YELT_",id_run,"/YELT_downsized_final"),sep="/")
unlink(path_dwzd_YELT,recursive=TRUE)
dir.create(path_dwzd_YELT,showWarnings=FALSE,recursive=TRUE)

#path_final_tables <-paste0(global_output,"/tmp_YELT")
print("premier path")
#print(path_final_tables)
#dir.create(path_final_tables,showWarnings=FALSE)

#save.image("Pre_YELT_data.RData")

# if Neutral profile is not defined, add it
# Clymene_referential$YELT_AREA_PROFILE<-Clymene_referential$YELT_AREA_PROFILE[PROFILE!="Neutral",]
# Clymene_referential$YELT_AREA_PROFILE<-rbind(Clymene_referential$YELT_AREA_PROFILE,list("Neutral",0,"Absolute",1,0))	

# force uniform weighting option
if (enable_weights==0){
  
  print("Forcing ELT weights to uniform weight values...")
  Stoch_loss_tables<-lapply(Stoch_loss_tables,function(l) l[,c("WEIGHT","PROFILE","TNT_SECONDARY_FLOOR"):=list(1,"Neutral",0)])
  area_weights_methods <- as.list(rep("entity_weights",length(Stoch_loss_tables)))
  names(area_weights_methods) <- names(Stoch_loss_tables)
  # keep weighting unchanged
}else if (enable_weights==1){
  
  print("Keeping original ELT weights, updating secondary severity floor...")
  Stoch_loss_tables<-lapply(Stoch_loss_tables,
                            function(l) {	l[,TNT_SECONDARY_FLOOR:=0];
                              l[Clymene_referential$YELT_AREA_PROFILE[,.(PROFILE,TNT_SECONDARY_FLOOR)],on=c(PROFILE="PROFILE"),
                                `:=` (TNT_SECONDARY_FLOOR=i.TNT_SECONDARY_FLOOR)]	;
                              l;	}	)
  
  area_weights_methods <- as.list(rep("entity_weights",length(Stoch_loss_tables)))
  names(area_weights_methods) <- names(Stoch_loss_tables)
  
  if(peril_type=="TE"){
    
    # For AOC : only write it for Central step
    dir.create(paste0(global_output,"/Inputs/Weighted_ELTs/Run_", id_run, "/"), recursive = T)
    
    for(tmp_city_name in names(Stoch_loss_tables)){
      
      tmp_area <- AREA[[tmp_city_name]]
      
      if(nrow(tmp_area)>2){
        
        tmp_region <- cities_referential[Name==tmp_city_name,Continent]
        weights_region <- weight_referential[[tmp_region]]
        weights_region <- weights_region[weight_referential$Target_mapping,on='Targets'][Shortname!="-99"]
        weights_region <- as.data.table(aggregate(weights_region[,..weights_classes],by=list(Shortname=weights_region$Shortname),FUN=sum))
        
        tmp_area[,weights_classes] <- 0 
        tmp_area <- as.data.frame(tmp_area)
        
        
        for(tmp_target in unique(weights_region$Shortname)){
          
          indices <- grep(tmp_area$WEIGHT,pattern = tmp_target)
          
          if(length(indices)>0){
            area_weights_methods[[tmp_city_name]] <- "osm_weights"
            
            target_weight <-  unlist(lapply(strsplit(tmp_area$WEIGHT[indices],split = "_"),function(l){
              
              
              as.numeric(l[grep(l,pattern = tmp_target)+1])
              
              
            }))
            
            
            tmp_area[indices,weights_classes] <-tmp_area[indices,weights_classes]+target_weight%*%as.matrix(weights_region[Shortname==tmp_target,..weights_classes])
            
          }
          
          
        }
        
        tmp_area <- as.data.table(tmp_area)
        tmp_cols <- c(colnames(Stoch_loss_tables[[tmp_city_name]]),weights_classes)
        tmp_area[,':='(roundedLAT=round(LAT,5),roundedLON=round(LON,5))]
        Stoch_loss_tables[[tmp_city_name]][,':='(roundedLAT=round(LAT,5),roundedLON=round(LON,5))]
        Stoch_loss_tables[[tmp_city_name]] <- tmp_area[Stoch_loss_tables[[tmp_city_name]],on=.(roundedLAT,roundedLON)][,..tmp_cols]
        
        if(area_weights_methods[[tmp_city_name]]=="entity_weights"){
          
          Stoch_loss_tables[[tmp_city_name]] <- Stoch_loss_tables[[tmp_city_name]][,-..weights_classes]
          #setnames(Stoch_loss_tables[[tmp_city_name]],old="WEIGHT",new="ALL_TNT")
          
        }else{
          
          Stoch_loss_tables[[tmp_city_name]] <- Stoch_loss_tables[[tmp_city_name]][,-"WEIGHT"]
          
        }
        
      }
      
      # For AOC : only write it for Central step
      fwrite(Stoch_loss_tables[[tmp_city_name]],file=paste0(global_output,"/Inputs/Weighted_ELTs/Run_", id_run, "/",tmp_city_name,".csv"))
      
    }
    
    
    
  }
  # update weighting	
}else if (enable_weights==2){
  
  print("Updating ELT profiles...")
  
  # normalizing user table
  Clymene_referential$YELT_AREA_PROFILE[,PROFILE:=as.character(Clymene_referential$YELT_AREA_PROFILE[,PROFILE])]
  if (sum(Clymene_referential$YELT_AREA_PROFILE[WEIGHT_TYPE=="Relative",WEIGHT])>=1){
    Clymene_referential$YELT_AREA_PROFILE[WEIGHT_TYPE=="Relative",WEIGHT]<-Clymene_referential$YELT_AREA_PROFILE[WEIGHT_TYPE=="Relative",WEIGHT]/sum(Clymene_referential$YELT_AREA_PROFILE[WEIGHT_TYPE=="Relative",WEIGHT])
    Clymene_referential$YELT_AREA_PROFILE<-Clymene_referential$YELT_AREA_PROFILE[WEIGHT_TYPE=="Relative",]
  }
  
  # list all maps profiles
  Area_profiles<-unique(unlist(lapply(AREA,function(l) unique(unlist(strsplit(l$PROFILE,"_"))))))
  
  # loop through each ELT 
  for (l_name in names(Stoch_loss_tables)){
    
    # recover ELT, ensure data formating is clean
    l_elt<-Stoch_loss_tables[[l_name]]
    set_colclass(l_elt,c("numeric","numeric","numeric","numeric","numeric","character"))
    l_elt[,c("LAT","LON"):=list(round(LAT,6),round(LON,6))]
    setkey(l_elt,LAT,LON)
    
    # recover original map linked to the ELT, ensure data formating is clean
    l_map<-data.table(AREA[[l_name]])
    set_colclass(l_map,c("numeric","numeric","numeric","character"))
    l_map[,c("LAT","LON"):=list(round(LAT,6),round(LON,6))]
    setkey(l_map,LAT,LON)
    
    # profiles that are not listed within the original are forced to neutral in user parameters
    missing_profiles<-setdiff(unique(l_map$PROFILE),Clymene_referential$YELT_AREA_PROFILE$PROFILE)
    l_map[PROFILE %in% missing_profiles,c("PROFILE","WEIGHT"):=list("Neutral",1)]
    
    # 1st step: absolute weights (if any) are set according to Clymene_referential	
    l_map[,WEIGHT_TYPE:="Relative"]
    l_map[Clymene_referential$YELT_AREA_PROFILE[WEIGHT_TYPE=="Absolute"],on=c(PROFILE="PROFILE"),
          `:=`  (
            WEIGHT=i.WEIGHT,
            WEIGHT_TYPE=i.WEIGHT_TYPE
          )]
    l_map[Clymene_referential$YELT_AREA_PROFILE[WEIGHT_TYPE=="Relative"],on=c(PROFILE="PROFILE"),
          `:=`  (
            WEIGHT=i.WEIGHT
          )]	
    
    # 2nd step: assess absolute weights corresponding to profiles expressed with relative weights
    l_map_new<-l_map[,.(N=.N),by=.(PROFILE,WEIGHT_TYPE)]
    l_map_new<-l_map[l_map_new,on=c(PROFILE="PROFILE",WEIGHT_TYPE="WEIGHT_TYPE"),mult="first"]
    l_map_new[,TotalWEIGHT:=0][,NewWEIGHT:=WEIGHT]
    l_map_new[WEIGHT_TYPE=="Absolute",TotalWEIGHT:=N*WEIGHT]
    l_map_new[WEIGHT_TYPE=="Relative",TotalWEIGHT:=N/WEIGHT*sum(WEIGHT)]
    
    target_relative<-sum(l_map_new[WEIGHT_TYPE=="Absolute",TotalWEIGHT])/(1-sum(l_map_new[WEIGHT_TYPE=="Relative",WEIGHT]))
    l_map_new[WEIGHT_TYPE=="Relative",NewWEIGHT:=WEIGHT*target_relative/N]
    l_map_new[,TotalWEIGHT:=(N*NewWEIGHT)][,TotalWEIGHT:=TotalWEIGHT/sum(TotalWEIGHT)]
    
    # merge NewWEIGHTS into l_map then into l_ELT
    l_map[l_map_new[,.(PROFILE,NewWEIGHT)],on=c(PROFILE="PROFILE"),`:=` (WEIGHT=NewWEIGHT)]
    l_elt[l_map,`:=` (WEIGHT=i.WEIGHT, PROFILE=i.PROFILE)]
    
    # set secondary severity_floor field
    l_elt<-l_elt[Clymene_referential$YELT_AREA_PROFILE[,.(PROFILE,TNT_SECONDARY_FLOOR)],on=c(PROFILE="PROFILE"),nomatch=0]
    
    # save l_elt and l_map
    Stoch_loss_tables[[l_name]]<-l_elt
    AREA[[l_name]]<-l_map
    
  }
}


# get YELT
# weight_referential <<- weight_referential
# area_weights_methods <<- area_weights_methods

Zones_simu_results<-get_YELT(area_program,YELT_trial_full_size,Stoch_loss_tables,DQR_factor,Mode="YELT",seed=0)
# [convergence study, unofficial seed disabled] Zones_simu_results_1<-get_YELT(area_program,YELT_trial_full_size,Stoch_loss_tables,DQR_factor,Mode="YELT",seed=1)
# [convergence study, unofficial seed disabled] Zones_simu_results_2<-get_YELT(area_program,YELT_trial_full_size,Stoch_loss_tables,DQR_factor,Mode="YELT",seed=2)
# [convergence study, unofficial seed disabled] Zones_simu_results_3<-get_YELT(area_program,YELT_trial_full_size,Stoch_loss_tables,DQR_factor,Mode="YELT",seed=3)
# [convergence study, unofficial seed disabled] Zones_simu_results_4<-get_YELT(area_program,YELT_trial_full_size,Stoch_loss_tables,DQR_factor,Mode="YELT",seed=4)
# [convergence study, unofficial seed disabled] Zones_simu_results_5<-get_YELT(area_program,YELT_trial_full_size,Stoch_loss_tables,DQR_factor,Mode="YELT",seed=5)
# [convergence study, unofficial seed disabled] Zones_simu_results_6<-get_YELT(area_program,YELT_trial_full_size,Stoch_loss_tables,DQR_factor,Mode="YELT",seed=6)
# [convergence study, unofficial seed disabled] Zones_simu_results_7<-get_YELT(area_program,YELT_trial_full_size,Stoch_loss_tables,DQR_factor,Mode="YELT",seed=7)
# [convergence study, unofficial seed disabled] Zones_simu_results_8<-get_YELT(area_program,YELT_trial_full_size,Stoch_loss_tables,DQR_factor,Mode="YELT",seed=8)
# [convergence study, unofficial seed disabled] Zones_simu_results_9<-get_YELT(area_program,YELT_trial_full_size,Stoch_loss_tables,DQR_factor,Mode="YELT",seed=9)

#	unlink(path_final_tables, recursive = T)

# remove the 
Stoch_loss_tables<-lapply(Stoch_loss_tables,function(l) l[,c("TNT_SECONDARY_FLOOR"):=list(NULL)])
Stoch_loss_tables <- lapply(Stoch_loss_tables,function(l){l[,-c(..weights_classes)]})
Harp_Pure_property_LoBS <<-  setdiff(colnames(Stoch_loss_tables[[1]]),c("LAT","LON","TNT","WEIGHT","PROFILE")) 

rm(Stoch_loss_tables)
gc()

# sensitivities are not run this way anymore.
#if (YELT_convergence_sensitivities==TRUE){
#	sensi_tmp<-list.files(path_full_YELT,pattern="*.YELT_stochastic_convergence_sensitivity.csv",full.names=TRUE,recursive=TRUE)
#	suppressWarnings(file.remove(sensi_tmp))
#	Zones_simu_results<-get_YELT(area_program,N_trials,Stoch_loss_tables,DQR_factor,Mode="Sensitivities",Save=FALSE)
#}


