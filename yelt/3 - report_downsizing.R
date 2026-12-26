## to be run on YELT mode results (not based on sensitivities mode outputs)
print("Starting downsizing step...")

#save.image("C:/Users/Y-BESSYROLAND/Documents/Terrorism_work/dwnz2.RData")

n_trial<-YELT_trial_full_size
Macro_Zones_simu_results<-list()
# [convergence study, unofficial seed disabled] Macro_Zones_simu_results_1<-list()
# [convergence study, unofficial seed disabled] Macro_Zones_simu_results_2<-list()
# [convergence study, unofficial seed disabled] Macro_Zones_simu_results_3<-list()
# [convergence study, unofficial seed disabled] Macro_Zones_simu_results_4<-list()
# [convergence study, unofficial seed disabled] Macro_Zones_simu_results_5<-list()
# [convergence study, unofficial seed disabled] Macro_Zones_simu_results_6<-list()
# [convergence study, unofficial seed disabled] Macro_Zones_simu_results_7<-list()
# [convergence study, unofficial seed disabled] Macro_Zones_simu_results_8<-list()
# [convergence study, unofficial seed disabled] Macro_Zones_simu_results_9<-list()
yearly_sim_Clymene_list<-list()
# [convergence study, unofficial seed disabled] yearly_sim_Clymene_list_1<-list()
# [convergence study, unofficial seed disabled] yearly_sim_Clymene_list_2<-list()
# [convergence study, unofficial seed disabled] yearly_sim_Clymene_list_3<-list()
# [convergence study, unofficial seed disabled] yearly_sim_Clymene_list_4<-list()
# [convergence study, unofficial seed disabled] yearly_sim_Clymene_list_5<-list()
# [convergence study, unofficial seed disabled] yearly_sim_Clymene_list_6<-list()
# [convergence study, unofficial seed disabled] yearly_sim_Clymene_list_7<-list()
# [convergence study, unofficial seed disabled] yearly_sim_Clymene_list_8<-list()
# [convergence study, unofficial seed disabled] yearly_sim_Clymene_list_9<-list()

# For AOC : save mapping
path_mapping <-paste0(global_output,"/Inputs/Mapping")
dir.create(path_mapping,showWarnings=FALSE,recursive=TRUE)
path_mapping <-paste0(global_output,"/Inputs/Mapping/Mapping_", id_run)
dir.create(path_mapping,showWarnings=FALSE,recursive=TRUE)
file.copy(from=mapping_clymene_catfile,to=path_mapping,recursive=TRUE)

mapping_clymene_catfile <- fread(mapping_clymene_catfile)
colnames(mapping_clymene_catfile) <- tolower(colnames(mapping_clymene_catfile))
# if supplementation was executed, assess yearly trial metrics to prepare downsizing

for(runID in names(area_program)){
  
  if(Run_supplementation==TRUE){          
    yearly_sim  <- yearly_complete[[runID]]
    yearly_complete[[runID]] <- NULL
  }else{
    yearly_sim  <- Zones_simu_results[[runID]]
    # [convergence study, unofficial seed disabled] yearly_sim_1  <- Zones_simu_results_1[[runID]]
    # [convergence study, unofficial seed disabled] yearly_sim_2  <- Zones_simu_results_2[[runID]]
    # [convergence study, unofficial seed disabled] yearly_sim_3  <- Zones_simu_results_3[[runID]]
    # [convergence study, unofficial seed disabled] yearly_sim_4  <- Zones_simu_results_4[[runID]]
    # [convergence study, unofficial seed disabled] yearly_sim_5  <- Zones_simu_results_5[[runID]]
    # [convergence study, unofficial seed disabled] yearly_sim_6  <- Zones_simu_results_6[[runID]]
    # [convergence study, unofficial seed disabled] yearly_sim_7  <- Zones_simu_results_7[[runID]]
    # [convergence study, unofficial seed disabled] yearly_sim_8  <- Zones_simu_results_8[[runID]]
    # [convergence study, unofficial seed disabled] yearly_sim_9  <- Zones_simu_results_9[[runID]]
    Zones_simu_results[[runID]] <- NULL
    # [convergence study, unofficial seed disabled] Zones_simu_results_1[[runID]] <- NULL
    # [convergence study, unofficial seed disabled] Zones_simu_results_2[[runID]] <- NULL
    # [convergence study, unofficial seed disabled] Zones_simu_results_3[[runID]] <- NULL
    # [convergence study, unofficial seed disabled] Zones_simu_results_4[[runID]] <- NULL
    # [convergence study, unofficial seed disabled] Zones_simu_results_5[[runID]] <- NULL
    # [convergence study, unofficial seed disabled] Zones_simu_results_6[[runID]] <- NULL
    # [convergence study, unofficial seed disabled] Zones_simu_results_7[[runID]] <- NULL
    # [convergence study, unofficial seed disabled] Zones_simu_results_8[[runID]] <- NULL
    # [convergence study, unofficial seed disabled] Zones_simu_results_9[[runID]] <- NULL
  }
  if(Run_supplementation){ #Then need to identiy which LoBs are supplemented or not for the reporting part
    
    All_lobs <- setdiff(colnames(yearly_sim),c("EVENTID",'YEAR',"AREA","LAT","LON","TNT","TOTAL_LOSS"))
    Harp_supplementation_lobs <- setdiff(All_lobs,Harp_Pure_property_LoBS)
    Supplementation_mapping <- mapping_clymene_catfile[harp_clymene_lob%in%Harp_supplementation_lobs,]
    Property_mapping <- mapping_clymene_catfile[harp_clymene_lob%in%Harp_Pure_property_LoBS,]
    
    supplementation_lobs <- unique(paste0(Supplementation_mapping$segment,"_",Supplementation_mapping$lobstec))
    Pure_property_LoBS <- unique(paste0(Property_mapping$segment,"_",Property_mapping$lobstec))
  }
  yearly_sim_Clymene_list[[runID]] <- yearly_sim
  # [convergence study, unofficial seed disabled] yearly_sim_Clymene_list_1[[runID]] <- yearly_sim_1
  # [convergence study, unofficial seed disabled] yearly_sim_Clymene_list_2[[runID]] <- yearly_sim_2
  # [convergence study, unofficial seed disabled] yearly_sim_Clymene_list_3[[runID]] <- yearly_sim_3
  # [convergence study, unofficial seed disabled] yearly_sim_Clymene_list_4[[runID]] <- yearly_sim_4
  # [convergence study, unofficial seed disabled] yearly_sim_Clymene_list_5[[runID]] <- yearly_sim_5
  # [convergence study, unofficial seed disabled] yearly_sim_Clymene_list_6[[runID]] <- yearly_sim_6
  # [convergence study, unofficial seed disabled] yearly_sim_Clymene_list_7[[runID]] <- yearly_sim_7
  # [convergence study, unofficial seed disabled] yearly_sim_Clymene_list_8[[runID]] <- yearly_sim_8
  # [convergence study, unofficial seed disabled] yearly_sim_Clymene_list_9[[runID]] <- yearly_sim_9
  yearly_sim <- as.data.table(from_clymene_to_lob_catfile(yearly_sim,mapping_clymene_catfile))
  # [convergence study, unofficial seed disabled] yearly_sim_1 <- as.data.table(from_clymene_to_lob_catfile(yearly_sim_1,mapping_clymene_catfile))
  # [convergence study, unofficial seed disabled] yearly_sim_2 <- as.data.table(from_clymene_to_lob_catfile(yearly_sim_2,mapping_clymene_catfile))
  # [convergence study, unofficial seed disabled] yearly_sim_3 <- as.data.table(from_clymene_to_lob_catfile(yearly_sim_3,mapping_clymene_catfile))
  # [convergence study, unofficial seed disabled] yearly_sim_4 <- as.data.table(from_clymene_to_lob_catfile(yearly_sim_4,mapping_clymene_catfile))
  # [convergence study, unofficial seed disabled] yearly_sim_5 <- as.data.table(from_clymene_to_lob_catfile(yearly_sim_5,mapping_clymene_catfile))
  # [convergence study, unofficial seed disabled] yearly_sim_6 <- as.data.table(from_clymene_to_lob_catfile(yearly_sim_6,mapping_clymene_catfile))
  # [convergence study, unofficial seed disabled] yearly_sim_7 <- as.data.table(from_clymene_to_lob_catfile(yearly_sim_7,mapping_clymene_catfile))
  # [convergence study, unofficial seed disabled] yearly_sim_8 <- as.data.table(from_clymene_to_lob_catfile(yearly_sim_8,mapping_clymene_catfile))
  # [convergence study, unofficial seed disabled] yearly_sim_9 <- as.data.table(from_clymene_to_lob_catfile(yearly_sim_9,mapping_clymene_catfile))
  
  catfile_segment_granularity <-  unique(unlist(lapply(strsplit(colnames(yearly_sim[,-c("EVENTID","YEAR" ,"AREA" ,"LAT" ,"LON"  ,"TNT"  ,"TOTAL_LOSS")]),split = "_"),function(l){l[1]})))
  # [convergence study, unofficial seed disabled] catfile_segment_granularity_1 <-  unique(unlist(lapply(strsplit(colnames(yearly_sim_1[,-c("EVENTID","YEAR" ,"AREA" ,"LAT" ,"LON"  ,"TNT"  ,"TOTAL_LOSS")]),split = "_"),function(l){l[1]})))
  # [convergence study, unofficial seed disabled] catfile_segment_granularity_2 <-  unique(unlist(lapply(strsplit(colnames(yearly_sim_2[,-c("EVENTID","YEAR" ,"AREA" ,"LAT" ,"LON"  ,"TNT"  ,"TOTAL_LOSS")]),split = "_"),function(l){l[1]})))
  # [convergence study, unofficial seed disabled] catfile_segment_granularity_3 <-  unique(unlist(lapply(strsplit(colnames(yearly_sim_3[,-c("EVENTID","YEAR" ,"AREA" ,"LAT" ,"LON"  ,"TNT"  ,"TOTAL_LOSS")]),split = "_"),function(l){l[1]})))
  # [convergence study, unofficial seed disabled] catfile_segment_granularity_4 <-  unique(unlist(lapply(strsplit(colnames(yearly_sim_4[,-c("EVENTID","YEAR" ,"AREA" ,"LAT" ,"LON"  ,"TNT"  ,"TOTAL_LOSS")]),split = "_"),function(l){l[1]})))
  # [convergence study, unofficial seed disabled] catfile_segment_granularity_5 <-  unique(unlist(lapply(strsplit(colnames(yearly_sim_5[,-c("EVENTID","YEAR" ,"AREA" ,"LAT" ,"LON"  ,"TNT"  ,"TOTAL_LOSS")]),split = "_"),function(l){l[1]})))
  # [convergence study, unofficial seed disabled] catfile_segment_granularity_6 <-  unique(unlist(lapply(strsplit(colnames(yearly_sim_6[,-c("EVENTID","YEAR" ,"AREA" ,"LAT" ,"LON"  ,"TNT"  ,"TOTAL_LOSS")]),split = "_"),function(l){l[1]})))
  # [convergence study, unofficial seed disabled] catfile_segment_granularity_7 <-  unique(unlist(lapply(strsplit(colnames(yearly_sim_7[,-c("EVENTID","YEAR" ,"AREA" ,"LAT" ,"LON"  ,"TNT"  ,"TOTAL_LOSS")]),split = "_"),function(l){l[1]})))
  # [convergence study, unofficial seed disabled] catfile_segment_granularity_8 <-  unique(unlist(lapply(strsplit(colnames(yearly_sim_8[,-c("EVENTID","YEAR" ,"AREA" ,"LAT" ,"LON"  ,"TNT"  ,"TOTAL_LOSS")]),split = "_"),function(l){l[1]})))
  # [convergence study, unofficial seed disabled] catfile_segment_granularity_9 <-  unique(unlist(lapply(strsplit(colnames(yearly_sim_9[,-c("EVENTID","YEAR" ,"AREA" ,"LAT" ,"LON"  ,"TNT"  ,"TOTAL_LOSS")]),split = "_"),function(l){l[1]})))
  
  # print(length(unique(yearly_sim[,YEAR])))
  tmp<-setdiff(colnames(yearly_sim),c("YEAR","EVENTID","LAT","LON", "TNT","AREA","TOTAL_LOSS"))
  # [convergence study, unofficial seed disabled] tmp_1<-setdiff(colnames(yearly_sim_1),c("YEAR","EVENTID","LAT","LON", "TNT","AREA","TOTAL_LOSS"))
  # [convergence study, unofficial seed disabled] tmp_2<-setdiff(colnames(yearly_sim_2),c("YEAR","EVENTID","LAT","LON", "TNT","AREA","TOTAL_LOSS"))
  # [convergence study, unofficial seed disabled] tmp_3<-setdiff(colnames(yearly_sim_3),c("YEAR","EVENTID","LAT","LON", "TNT","AREA","TOTAL_LOSS"))
  # [convergence study, unofficial seed disabled] tmp_4<-setdiff(colnames(yearly_sim_4),c("YEAR","EVENTID","LAT","LON", "TNT","AREA","TOTAL_LOSS"))
  # [convergence study, unofficial seed disabled] tmp_5<-setdiff(colnames(yearly_sim_5),c("YEAR","EVENTID","LAT","LON", "TNT","AREA","TOTAL_LOSS"))
  # [convergence study, unofficial seed disabled] tmp_6<-setdiff(colnames(yearly_sim_6),c("YEAR","EVENTID","LAT","LON", "TNT","AREA","TOTAL_LOSS"))
  # [convergence study, unofficial seed disabled] tmp_7<-setdiff(colnames(yearly_sim_7),c("YEAR","EVENTID","LAT","LON", "TNT","AREA","TOTAL_LOSS"))
  # [convergence study, unofficial seed disabled] tmp_8<-setdiff(colnames(yearly_sim_8),c("YEAR","EVENTID","LAT","LON", "TNT","AREA","TOTAL_LOSS"))
  # [convergence study, unofficial seed disabled] tmp_9<-setdiff(colnames(yearly_sim_9),c("YEAR","EVENTID","LAT","LON", "TNT","AREA","TOTAL_LOSS"))

  yelt_sim<-yearly_sim[,c("YEAR","EVENTID","LAT","LON", "TNT","AREA")]
  # [convergence study, unofficial seed disabled] yelt_sim_1<-yearly_sim_1[,c("YEAR","EVENTID","LAT","LON", "TNT","AREA")]
  # [convergence study, unofficial seed disabled] yelt_sim_2<-yearly_sim_2[,c("YEAR","EVENTID","LAT","LON", "TNT","AREA")]
  # [convergence study, unofficial seed disabled] yelt_sim_3<-yearly_sim_3[,c("YEAR","EVENTID","LAT","LON", "TNT","AREA")]
  # [convergence study, unofficial seed disabled] yelt_sim_4<-yearly_sim_4[,c("YEAR","EVENTID","LAT","LON", "TNT","AREA")]
  # [convergence study, unofficial seed disabled] yelt_sim_5<-yearly_sim_5[,c("YEAR","EVENTID","LAT","LON", "TNT","AREA")]
  # [convergence study, unofficial seed disabled] yelt_sim_6<-yearly_sim_6[,c("YEAR","EVENTID","LAT","LON", "TNT","AREA")]
  # [convergence study, unofficial seed disabled] yelt_sim_7<-yearly_sim_7[,c("YEAR","EVENTID","LAT","LON", "TNT","AREA")]
  # [convergence study, unofficial seed disabled] yelt_sim_8<-yearly_sim_8[,c("YEAR","EVENTID","LAT","LON", "TNT","AREA")]
  # [convergence study, unofficial seed disabled] yelt_sim_9<-yearly_sim_9[,c("YEAR","EVENTID","LAT","LON", "TNT","AREA")]

  yearly_sim$TOTAL_LOSS<-rowSums(yearly_sim[,..tmp])
  # [convergence study, unofficial seed disabled] yearly_sim_1$TOTAL_LOSS<-rowSums(yearly_sim_1[,..tmp_1])
  # [convergence study, unofficial seed disabled] yearly_sim_2$TOTAL_LOSS<-rowSums(yearly_sim_2[,..tmp_2])
  # [convergence study, unofficial seed disabled] yearly_sim_3$TOTAL_LOSS<-rowSums(yearly_sim_3[,..tmp_3])
  # [convergence study, unofficial seed disabled] yearly_sim_4$TOTAL_LOSS<-rowSums(yearly_sim_4[,..tmp_4])
  # [convergence study, unofficial seed disabled] yearly_sim_5$TOTAL_LOSS<-rowSums(yearly_sim_5[,..tmp_5])
  # [convergence study, unofficial seed disabled] yearly_sim_6$TOTAL_LOSS<-rowSums(yearly_sim_6[,..tmp_6])
  # [convergence study, unofficial seed disabled] yearly_sim_7$TOTAL_LOSS<-rowSums(yearly_sim_7[,..tmp_7])
  # [convergence study, unofficial seed disabled] yearly_sim_8$TOTAL_LOSS<-rowSums(yearly_sim_8[,..tmp_8])
  # [convergence study, unofficial seed disabled] yearly_sim_9$TOTAL_LOSS<-rowSums(yearly_sim_9[,..tmp_9])

  yelt_sim[,TOTAL_LOSS:=yearly_sim[,TOTAL_LOSS]]
  # [convergence study, unofficial seed disabled] yelt_sim_1[,TOTAL_LOSS:=yearly_sim_1[,TOTAL_LOSS]]
  # [convergence study, unofficial seed disabled] yelt_sim_2[,TOTAL_LOSS:=yearly_sim_2[,TOTAL_LOSS]]
  # [convergence study, unofficial seed disabled] yelt_sim_3[,TOTAL_LOSS:=yearly_sim_3[,TOTAL_LOSS]]
  # [convergence study, unofficial seed disabled] yelt_sim_4[,TOTAL_LOSS:=yearly_sim_4[,TOTAL_LOSS]]
  # [convergence study, unofficial seed disabled] yelt_sim_5[,TOTAL_LOSS:=yearly_sim_5[,TOTAL_LOSS]]
  # [convergence study, unofficial seed disabled] yelt_sim_6[,TOTAL_LOSS:=yearly_sim_6[,TOTAL_LOSS]]
  # [convergence study, unofficial seed disabled] yelt_sim_7[,TOTAL_LOSS:=yearly_sim_7[,TOTAL_LOSS]]
  # [convergence study, unofficial seed disabled] yelt_sim_8[,TOTAL_LOSS:=yearly_sim_8[,TOTAL_LOSS]]
  # [convergence study, unofficial seed disabled] yelt_sim_9[,TOTAL_LOSS:=yearly_sim_9[,TOTAL_LOSS]]

  # writes validation files
  # full simulation catfile               
  if(save_YELT_full_size==TRUE){
    fwrite(yearly_sim,file=paste(paste(path_full_YELT,"/",runID,sep=""),formatC(n_trial, format = "e",digits = 0),"trials","YELT_full_size.csv",sep="_"),sep=",",dec=".",row.names=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(yearly_sim_1,file=paste(paste(path_full_YELT,"/",runID,sep=""),formatC(n_trial, format = "e",digits = 0),"trials","YELT_full_size_1.csv",sep="_"),sep=",",dec=".",row.names=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(yearly_sim_2,file=paste(paste(path_full_YELT,"/",runID,sep=""),formatC(n_trial, format = "e",digits = 0),"trials","YELT_full_size_2.csv",sep="_"),sep=",",dec=".",row.names=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(yearly_sim_3,file=paste(paste(path_full_YELT,"/",runID,sep=""),formatC(n_trial, format = "e",digits = 0),"trials","YELT_full_size_3.csv",sep="_"),sep=",",dec=".",row.names=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(yearly_sim_4,file=paste(paste(path_full_YELT,"/",runID,sep=""),formatC(n_trial, format = "e",digits = 0),"trials","YELT_full_size_4.csv",sep="_"),sep=",",dec=".",row.names=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(yearly_sim_5,file=paste(paste(path_full_YELT,"/",runID,sep=""),formatC(n_trial, format = "e",digits = 0),"trials","YELT_full_size_5.csv",sep="_"),sep=",",dec=".",row.names=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(yearly_sim_6,file=paste(paste(path_full_YELT,"/",runID,sep=""),formatC(n_trial, format = "e",digits = 0),"trials","YELT_full_size_6.csv",sep="_"),sep=",",dec=".",row.names=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(yearly_sim_7,file=paste(paste(path_full_YELT,"/",runID,sep=""),formatC(n_trial, format = "e",digits = 0),"trials","YELT_full_size_7.csv",sep="_"),sep=",",dec=".",row.names=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(yearly_sim_8,file=paste(paste(path_full_YELT,"/",runID,sep=""),formatC(n_trial, format = "e",digits = 0),"trials","YELT_full_size_8.csv",sep="_"),sep=",",dec=".",row.names=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(yearly_sim_9,file=paste(paste(path_full_YELT,"/",runID,sep=""),formatC(n_trial, format = "e",digits = 0),"trials","YELT_full_size_9.csv",sep="_"),sep=",",dec=".",row.names=FALSE)
  }
  
  # AEP200 detail
  yearly_summary <- get_sim_QT(yearly_sim, 0.995)
  # [convergence study, unofficial seed disabled] yearly_summary_1 <- get_sim_QT(yearly_sim_1, 0.995)
  # [convergence study, unofficial seed disabled] yearly_summary_2 <- get_sim_QT(yearly_sim_2, 0.995)
  # [convergence study, unofficial seed disabled] yearly_summary_3 <- get_sim_QT(yearly_sim_3, 0.995)
  # [convergence study, unofficial seed disabled] yearly_summary_4 <- get_sim_QT(yearly_sim_4, 0.995)
  # [convergence study, unofficial seed disabled] yearly_summary_5 <- get_sim_QT(yearly_sim_5, 0.995)
  # [convergence study, unofficial seed disabled] yearly_summary_6 <- get_sim_QT(yearly_sim_6, 0.995)
  # [convergence study, unofficial seed disabled] yearly_summary_7 <- get_sim_QT(yearly_sim_7, 0.995)
  # [convergence study, unofficial seed disabled] yearly_summary_8 <- get_sim_QT(yearly_sim_8, 0.995)
  # [convergence study, unofficial seed disabled] yearly_summary_9 <- get_sim_QT(yearly_sim_9, 0.995)
  
  # For AoC : only save it for Central run
  if(id_run == "Central"){
    fwrite(yearly_summary$Scen_detail, file=paste(paste(path_full_YELT,"/",runID,sep=""),formatC(n_trial, format = "e",digits = 0),"YELT_Complete_full_size_99.5_Scenario_detail.csv",sep="_"),sep=",",dec=".",row.names=FALSE,append=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(yearly_summary_1$Scen_detail, file=paste(paste(path_full_YELT,"/",runID,sep=""),formatC(n_trial, format = "e",digits = 0),"YELT_Complete_full_size_99.5_Scenario_detail_1.csv",sep="_"),sep=",",dec=".",row.names=FALSE,append=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(yearly_summary_2$Scen_detail, file=paste(paste(path_full_YELT,"/",runID,sep=""),formatC(n_trial, format = "e",digits = 0),"YELT_Complete_full_size_99.5_Scenario_detail_2.csv",sep="_"),sep=",",dec=".",row.names=FALSE,append=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(yearly_summary_3$Scen_detail, file=paste(paste(path_full_YELT,"/",runID,sep=""),formatC(n_trial, format = "e",digits = 0),"YELT_Complete_full_size_99.5_Scenario_detail_3.csv",sep="_"),sep=",",dec=".",row.names=FALSE,append=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(yearly_summary_4$Scen_detail, file=paste(paste(path_full_YELT,"/",runID,sep=""),formatC(n_trial, format = "e",digits = 0),"YELT_Complete_full_size_99.5_Scenario_detail_4.csv",sep="_"),sep=",",dec=".",row.names=FALSE,append=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(yearly_summary_5$Scen_detail, file=paste(paste(path_full_YELT,"/",runID,sep=""),formatC(n_trial, format = "e",digits = 0),"YELT_Complete_full_size_99.5_Scenario_detail_5.csv",sep="_"),sep=",",dec=".",row.names=FALSE,append=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(yearly_summary_6$Scen_detail, file=paste(paste(path_full_YELT,"/",runID,sep=""),formatC(n_trial, format = "e",digits = 0),"YELT_Complete_full_size_99.5_Scenario_detail_6.csv",sep="_"),sep=",",dec=".",row.names=FALSE,append=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(yearly_summary_7$Scen_detail, file=paste(paste(path_full_YELT,"/",runID,sep=""),formatC(n_trial, format = "e",digits = 0),"YELT_Complete_full_size_99.5_Scenario_detail_7.csv",sep="_"),sep=",",dec=".",row.names=FALSE,append=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(yearly_summary_8$Scen_detail, file=paste(paste(path_full_YELT,"/",runID,sep=""),formatC(n_trial, format = "e",digits = 0),"YELT_Complete_full_size_99.5_Scenario_detail_8.csv",sep="_"),sep=",",dec=".",row.names=FALSE,append=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(yearly_summary_9$Scen_detail, file=paste(paste(path_full_YELT,"/",runID,sep=""),formatC(n_trial, format = "e",digits = 0),"YELT_Complete_full_size_99.5_Scenario_detail_9.csv",sep="_"),sep=",",dec=".",row.names=FALSE,append=FALSE)
  }
  
  # Main full size YELT metrics
  tmp <- c("Mean"=yearly_summary[["Mean"]], "Var"=yearly_summary[["Scen_VaR"]], "TVar"=yearly_summary[["Scen_TVaR"]])
  tmp <- data.frame(t(c(Area=runID, Sim_size=n_trial, tmp)))
  # [convergence study, unofficial seed disabled] tmp_1 <- c("Mean"=yearly_summary_1[["Mean"]], "Var"=yearly_summary_1[["Scen_VaR"]], "TVar"=yearly_summary_1[["Scen_TVaR"]])
  # [convergence study, unofficial seed disabled] tmp_1 <- data.frame(t(c(Area=runID, Sim_size=n_trial, tmp_1)))
  # [convergence study, unofficial seed disabled] tmp_2 <- c("Mean"=yearly_summary_2[["Mean"]], "Var"=yearly_summary_2[["Scen_VaR"]], "TVar"=yearly_summary_2[["Scen_TVaR"]])
  # [convergence study, unofficial seed disabled] tmp_2 <- data.frame(t(c(Area=runID, Sim_size=n_trial, tmp_2)))
  # [convergence study, unofficial seed disabled] tmp_3 <- c("Mean"=yearly_summary_3[["Mean"]], "Var"=yearly_summary_3[["Scen_VaR"]], "TVar"=yearly_summary_3[["Scen_TVaR"]])
  # [convergence study, unofficial seed disabled] tmp_3 <- data.frame(t(c(Area=runID, Sim_size=n_trial, tmp_3)))
  # [convergence study, unofficial seed disabled] tmp_4 <- c("Mean"=yearly_summary_4[["Mean"]], "Var"=yearly_summary_4[["Scen_VaR"]], "TVar"=yearly_summary_4[["Scen_TVaR"]])
  # [convergence study, unofficial seed disabled] tmp_4 <- data.frame(t(c(Area=runID, Sim_size=n_trial, tmp_4)))
  # [convergence study, unofficial seed disabled] tmp_5 <- c("Mean"=yearly_summary_5[["Mean"]], "Var"=yearly_summary_5[["Scen_VaR"]], "TVar"=yearly_summary_5[["Scen_TVaR"]])
  # [convergence study, unofficial seed disabled] tmp_5 <- data.frame(t(c(Area=runID, Sim_size=n_trial, tmp_5)))
  # [convergence study, unofficial seed disabled] tmp_6 <- c("Mean"=yearly_summary_6[["Mean"]], "Var"=yearly_summary_6[["Scen_VaR"]], "TVar"=yearly_summary_6[["Scen_TVaR"]])
  # [convergence study, unofficial seed disabled] tmp_6 <- data.frame(t(c(Area=runID, Sim_size=n_trial, tmp_6)))
  # [convergence study, unofficial seed disabled] tmp_7 <- c("Mean"=yearly_summary_7[["Mean"]], "Var"=yearly_summary_7[["Scen_VaR"]], "TVar"=yearly_summary_7[["Scen_TVaR"]])
  # [convergence study, unofficial seed disabled] tmp_7 <- data.frame(t(c(Area=runID, Sim_size=n_trial, tmp_7)))
  # [convergence study, unofficial seed disabled] tmp_8 <- c("Mean"=yearly_summary_8[["Mean"]], "Var"=yearly_summary_8[["Scen_VaR"]], "TVar"=yearly_summary_8[["Scen_TVaR"]])
  # [convergence study, unofficial seed disabled] tmp_8 <- data.frame(t(c(Area=runID, Sim_size=n_trial, tmp_8)))
  # [convergence study, unofficial seed disabled] tmp_9 <- c("Mean"=yearly_summary_9[["Mean"]], "Var"=yearly_summary_9[["Scen_VaR"]], "TVar"=yearly_summary_9[["Scen_TVaR"]])
  # [convergence study, unofficial seed disabled] tmp_9 <- data.frame(t(c(Area=runID, Sim_size=n_trial, tmp_9)))
  
  # For AoC : only save it for Central run
  if(id_run == "Central"){
    fwrite(tmp, file=paste(paste(path_full_YELT,"/",runID,sep=""),"YELT_Complete_full_size_simulated_KPI.csv",sep="_"),row.names=FALSE,sep=",",dec=".",append=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_1, file=paste(paste(path_full_YELT,"/",runID,sep=""),"YELT_Complete_full_size_simulated_KPI_1.csv",sep="_"),row.names=FALSE,sep=",",dec=".",append=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_2, file=paste(paste(path_full_YELT,"/",runID,sep=""),"YELT_Complete_full_size_simulated_KPI_2.csv",sep="_"),row.names=FALSE,sep=",",dec=".",append=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_3, file=paste(paste(path_full_YELT,"/",runID,sep=""),"YELT_Complete_full_size_simulated_KPI_3.csv",sep="_"),row.names=FALSE,sep=",",dec=".",append=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_4, file=paste(paste(path_full_YELT,"/",runID,sep=""),"YELT_Complete_full_size_simulated_KPI_4.csv",sep="_"),row.names=FALSE,sep=",",dec=".",append=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_5, file=paste(paste(path_full_YELT,"/",runID,sep=""),"YELT_Complete_full_size_simulated_KPI_5.csv",sep="_"),row.names=FALSE,sep=",",dec=".",append=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_6, file=paste(paste(path_full_YELT,"/",runID,sep=""),"YELT_Complete_full_size_simulated_KPI_6.csv",sep="_"),row.names=FALSE,sep=",",dec=".",append=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_7, file=paste(paste(path_full_YELT,"/",runID,sep=""),"YELT_Complete_full_size_simulated_KPI_7.csv",sep="_"),row.names=FALSE,sep=",",dec=".",append=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_8, file=paste(paste(path_full_YELT,"/",runID,sep=""),"YELT_Complete_full_size_simulated_KPI_8.csv",sep="_"),row.names=FALSE,sep=",",dec=".",append=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_9, file=paste(paste(path_full_YELT,"/",runID,sep=""),"YELT_Complete_full_size_simulated_KPI_9.csv",sep="_"),row.names=FALSE,sep=",",dec=".",append=FALSE)
  }
  
  # stores current runID YELT variables
  tmp_results <- list(list(YELT=yelt_sim, YELT_data=yearly_sim, YELT_summary=yearly_summary))
  names(tmp_results) <- runID
  Macro_Zones_simu_results <- c(Macro_Zones_simu_results, tmp_results)
  
  # [convergence study, unofficial seed disabled] tmp_results_1 <- list(list(YELT=yelt_sim_1, YELT_data=yearly_sim_1, YELT_summary=yearly_summary_1))
  # [convergence study, unofficial seed disabled] names(tmp_results_1) <- runID
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_1 <- c(Macro_Zones_simu_results_1, tmp_results_1)
  
  # [convergence study, unofficial seed disabled] tmp_results_2 <- list(list(YELT=yelt_sim_2, YELT_data=yearly_sim_2, YELT_summary=yearly_summary_2))
  # [convergence study, unofficial seed disabled] names(tmp_results_2) <- runID
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_2 <- c(Macro_Zones_simu_results_2, tmp_results_2)
  
  # [convergence study, unofficial seed disabled] tmp_results_3 <- list(list(YELT=yelt_sim_3, YELT_data=yearly_sim_3, YELT_summary=yearly_summary_3))
  # [convergence study, unofficial seed disabled] names(tmp_results_3) <- runID
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_3 <- c(Macro_Zones_simu_results_3, tmp_results_3)
  
  # [convergence study, unofficial seed disabled] tmp_results_4 <- list(list(YELT=yelt_sim_4, YELT_data=yearly_sim_4, YELT_summary=yearly_summary_4))
  # [convergence study, unofficial seed disabled] names(tmp_results_4) <- runID
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_4 <- c(Macro_Zones_simu_results_4, tmp_results_4)
  
  # [convergence study, unofficial seed disabled] tmp_results_5 <- list(list(YELT=yelt_sim_5, YELT_data=yearly_sim_5, YELT_summary=yearly_summary_5))
  # [convergence study, unofficial seed disabled] names(tmp_results_5) <- runID
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_5 <- c(Macro_Zones_simu_results_5, tmp_results_5)
  
  # [convergence study, unofficial seed disabled] tmp_results_6 <- list(list(YELT=yelt_sim_6, YELT_data=yearly_sim_6, YELT_summary=yearly_summary_6))
  # [convergence study, unofficial seed disabled] names(tmp_results_6) <- runID
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_6 <- c(Macro_Zones_simu_results_6, tmp_results_6)
  
  # [convergence study, unofficial seed disabled] tmp_results_7 <- list(list(YELT=yelt_sim_7, YELT_data=yearly_sim_7, YELT_summary=yearly_summary_7))
  # [convergence study, unofficial seed disabled] names(tmp_results_7) <- runID
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_7 <- c(Macro_Zones_simu_results_7, tmp_results_7)
  
  # [convergence study, unofficial seed disabled] tmp_results_8 <- list(list(YELT=yelt_sim_8, YELT_data=yearly_sim_8, YELT_summary=yearly_summary_8))
  # [convergence study, unofficial seed disabled] names(tmp_results_8) <- runID
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_8 <- c(Macro_Zones_simu_results_8, tmp_results_8)
  
  # [convergence study, unofficial seed disabled] tmp_results_9 <- list(list(YELT=yelt_sim_9, YELT_data=yearly_sim_9, YELT_summary=yearly_summary_9))
  # [convergence study, unofficial seed disabled] names(tmp_results_9) <- runID
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_9 <- c(Macro_Zones_simu_results_9, tmp_results_9)
}

# [convergence study, unofficial seed disabled] rm(tmp_results, tmp_results_1, tmp_results_2, tmp_results_3, tmp_results_4, tmp_results_5, tmp_results_6, tmp_results_7, tmp_results_8, tmp_results_9,
   # [convergence study, unofficial seed disabled] yearly_summary, yearly_summary_1, yearly_summary_2, yearly_summary_3, yearly_summary_4, yearly_summary_5, yearly_summary_6, yearly_summary_7, yearly_summary_8, yearly_summary_9,
   # [convergence study, unofficial seed disabled] yearly_sim, yearly_sim_1, yearly_sim_2, yearly_sim_3, yearly_sim_4, yearly_sim_5, yearly_sim_6, yearly_sim_7, yearly_sim_8, yearly_sim_9,
   # [convergence study, unofficial seed disabled] yelt_sim, yelt_sim_1, yelt_sim_2, yelt_sim_3, yelt_sim_4, yelt_sim_5, yelt_sim_6, yelt_sim_7, yelt_sim_8, yelt_sim_9,
   # [convergence study, unofficial seed disabled] yearly_complete)
rm(tmp_results, yearly_summary, yearly_sim, yelt_sim, yearly_complete)
gc()

Macro_Zones_simu_results_reporting <- list()
# [convergence study, unofficial seed disabled] Macro_Zones_simu_results_reporting_1 <- list()
# [convergence study, unofficial seed disabled] Macro_Zones_simu_results_reporting_2 <- list()
# [convergence study, unofficial seed disabled] Macro_Zones_simu_results_reporting_3 <- list()
# [convergence study, unofficial seed disabled] Macro_Zones_simu_results_reporting_4 <- list()
# [convergence study, unofficial seed disabled] Macro_Zones_simu_results_reporting_5 <- list()
# [convergence study, unofficial seed disabled] Macro_Zones_simu_results_reporting_6 <- list()
# [convergence study, unofficial seed disabled] Macro_Zones_simu_results_reporting_7 <- list()
# [convergence study, unofficial seed disabled] Macro_Zones_simu_results_reporting_8 <- list()
# [convergence study, unofficial seed disabled] Macro_Zones_simu_results_reporting_9 <- list()

# downsizing procedure
for (z in names(Macro_Zones_simu_results)){
  
  print(paste("Starting downsizing for ",z,sep=""))
  yearly_sim_Clymene <- yearly_sim_Clymene_list[[z]]
  # [convergence study, unofficial seed disabled] yearly_sim_Clymene_1 <- yearly_sim_Clymene_list_1[[z]]
  # [convergence study, unofficial seed disabled] yearly_sim_Clymene_2 <- yearly_sim_Clymene_list_2[[z]]
  # [convergence study, unofficial seed disabled] yearly_sim_Clymene_3 <- yearly_sim_Clymene_list_3[[z]]
  # [convergence study, unofficial seed disabled] yearly_sim_Clymene_4 <- yearly_sim_Clymene_list_4[[z]]
  # [convergence study, unofficial seed disabled] yearly_sim_Clymene_5 <- yearly_sim_Clymene_list_5[[z]]
  # [convergence study, unofficial seed disabled] yearly_sim_Clymene_6 <- yearly_sim_Clymene_list_6[[z]]
  # [convergence study, unofficial seed disabled] yearly_sim_Clymene_7 <- yearly_sim_Clymene_list_7[[z]]
  # [convergence study, unofficial seed disabled] yearly_sim_Clymene_8 <- yearly_sim_Clymene_list_8[[z]]
  # [convergence study, unofficial seed disabled] yearly_sim_Clymene_9 <- yearly_sim_Clymene_list_9[[z]]
  
  # creates output directory
  path_dwzd_tmp <- paste(path_dwzd_YELT,z,sep="/")
  unlink(path_dwzd_tmp,recursive=TRUE)
  dir.create(path_dwzd_tmp, showWarnings = FALSE)
  
  # retrieves necessary column for the catfile creation
  zone_yelt <- Macro_Zones_simu_results[[z]][["YELT"]]
  # [convergence study, unofficial seed disabled] zone_yelt_1 <- Macro_Zones_simu_results_1[[z]][["YELT"]]
  # [convergence study, unofficial seed disabled] zone_yelt_2 <- Macro_Zones_simu_results_2[[z]][["YELT"]]
  # [convergence study, unofficial seed disabled] zone_yelt_3 <- Macro_Zones_simu_results_3[[z]][["YELT"]]
  # [convergence study, unofficial seed disabled] zone_yelt_4 <- Macro_Zones_simu_results_4[[z]][["YELT"]]
  # [convergence study, unofficial seed disabled] zone_yelt_5 <- Macro_Zones_simu_results_5[[z]][["YELT"]]
  # [convergence study, unofficial seed disabled] zone_yelt_6 <- Macro_Zones_simu_results_6[[z]][["YELT"]]
  # [convergence study, unofficial seed disabled] zone_yelt_7 <- Macro_Zones_simu_results_7[[z]][["YELT"]]
  # [convergence study, unofficial seed disabled] zone_yelt_8 <- Macro_Zones_simu_results_8[[z]][["YELT"]]
  # [convergence study, unofficial seed disabled] zone_yelt_9 <- Macro_Zones_simu_results_9[[z]][["YELT"]]
  
  segment_yelt <- Macro_Zones_simu_results[[z]][["YELT_data"]]
  # [convergence study, unofficial seed disabled] segment_yelt_1 <- Macro_Zones_simu_results_1[[z]][["YELT_data"]]
  # [convergence study, unofficial seed disabled] segment_yelt_2 <- Macro_Zones_simu_results_2[[z]][["YELT_data"]]
  # [convergence study, unofficial seed disabled] segment_yelt_3 <- Macro_Zones_simu_results_3[[z]][["YELT_data"]]
  # [convergence study, unofficial seed disabled] segment_yelt_4 <- Macro_Zones_simu_results_4[[z]][["YELT_data"]]
  # [convergence study, unofficial seed disabled] segment_yelt_5 <- Macro_Zones_simu_results_5[[z]][["YELT_data"]]
  # [convergence study, unofficial seed disabled] segment_yelt_6 <- Macro_Zones_simu_results_6[[z]][["YELT_data"]]
  # [convergence study, unofficial seed disabled] segment_yelt_7 <- Macro_Zones_simu_results_7[[z]][["YELT_data"]]
  # [convergence study, unofficial seed disabled] segment_yelt_8 <- Macro_Zones_simu_results_8[[z]][["YELT_data"]]
  # [convergence study, unofficial seed disabled] segment_yelt_9 <- Macro_Zones_simu_results_9[[z]][["YELT_data"]]
  
  lob_names <- setdiff(colnames(segment_yelt),c("YEAR","EVENTID","AREA","LAT","LON", "TNT","TOTAL_LOSS"))
  # [convergence study, unofficial seed disabled] lob_names_1 <- setdiff(colnames(segment_yelt_1),c("YEAR","EVENTID","AREA","LAT","LON", "TNT","TOTAL_LOSS"))
  # [convergence study, unofficial seed disabled] lob_names_2 <- setdiff(colnames(segment_yelt_2),c("YEAR","EVENTID","AREA","LAT","LON", "TNT","TOTAL_LOSS"))
  # [convergence study, unofficial seed disabled] lob_names_3 <- setdiff(colnames(segment_yelt_3),c("YEAR","EVENTID","AREA","LAT","LON", "TNT","TOTAL_LOSS"))
  # [convergence study, unofficial seed disabled] lob_names_4 <- setdiff(colnames(segment_yelt_4),c("YEAR","EVENTID","AREA","LAT","LON", "TNT","TOTAL_LOSS"))
  # [convergence study, unofficial seed disabled] lob_names_5 <- setdiff(colnames(segment_yelt_5),c("YEAR","EVENTID","AREA","LAT","LON", "TNT","TOTAL_LOSS"))
  # [convergence study, unofficial seed disabled] lob_names_6 <- setdiff(colnames(segment_yelt_6),c("YEAR","EVENTID","AREA","LAT","LON", "TNT","TOTAL_LOSS"))
  # [convergence study, unofficial seed disabled] lob_names_7 <- setdiff(colnames(segment_yelt_7),c("YEAR","EVENTID","AREA","LAT","LON", "TNT","TOTAL_LOSS"))
  # [convergence study, unofficial seed disabled] lob_names_8 <- setdiff(colnames(segment_yelt_8),c("YEAR","EVENTID","AREA","LAT","LON", "TNT","TOTAL_LOSS"))
  # [convergence study, unofficial seed disabled] lob_names_9 <- setdiff(colnames(segment_yelt_9),c("YEAR","EVENTID","AREA","LAT","LON", "TNT","TOTAL_LOSS"))
  
  base_names <- c("YEAR","EVENTID")
  
  Macro_Zones_simu_results[[z]][["YELT_segment"]] <- list()
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_1[[z]][["YELT_segment"]] <- list()
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_2[[z]][["YELT_segment"]] <- list()
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_3[[z]][["YELT_segment"]] <- list()
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_4[[z]][["YELT_segment"]] <- list()
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_5[[z]][["YELT_segment"]] <- list()
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_6[[z]][["YELT_segment"]] <- list()
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_7[[z]][["YELT_segment"]] <- list()
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_8[[z]][["YELT_segment"]] <- list()
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_9[[z]][["YELT_segment"]] <- list()
  
  for (segment in catfile_segment_granularity){
    Macro_Zones_simu_results[[z]][["YELT_segment"]] <- c(Macro_Zones_simu_results[[z]][["YELT_segment"]], list(lob_names[grep(paste("^",segment,"_",sep=""),lob_names)]))
    # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_1[[z]][["YELT_segment"]] <- c(Macro_Zones_simu_results_1[[z]][["YELT_segment"]], list(lob_names_1[grep(paste("^",segment,"_",sep=""),lob_names_1)]))
    # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_2[[z]][["YELT_segment"]] <- c(Macro_Zones_simu_results_2[[z]][["YELT_segment"]], list(lob_names_2[grep(paste("^",segment,"_",sep=""),lob_names_2)]))
    # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_3[[z]][["YELT_segment"]] <- c(Macro_Zones_simu_results_3[[z]][["YELT_segment"]], list(lob_names_3[grep(paste("^",segment,"_",sep=""),lob_names_3)]))
    # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_4[[z]][["YELT_segment"]] <- c(Macro_Zones_simu_results_4[[z]][["YELT_segment"]], list(lob_names_4[grep(paste("^",segment,"_",sep=""),lob_names_4)]))
    # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_5[[z]][["YELT_segment"]] <- c(Macro_Zones_simu_results_5[[z]][["YELT_segment"]], list(lob_names_5[grep(paste("^",segment,"_",sep=""),lob_names_5)]))
    # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_6[[z]][["YELT_segment"]] <- c(Macro_Zones_simu_results_6[[z]][["YELT_segment"]], list(lob_names_6[grep(paste("^",segment,"_",sep=""),lob_names_6)]))
    # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_7[[z]][["YELT_segment"]] <- c(Macro_Zones_simu_results_7[[z]][["YELT_segment"]], list(lob_names_7[grep(paste("^",segment,"_",sep=""),lob_names_7)]))
    # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_8[[z]][["YELT_segment"]] <- c(Macro_Zones_simu_results_8[[z]][["YELT_segment"]], list(lob_names_8[grep(paste("^",segment,"_",sep=""),lob_names_8)]))
    # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_9[[z]][["YELT_segment"]] <- c(Macro_Zones_simu_results_9[[z]][["YELT_segment"]], list(lob_names_9[grep(paste("^",segment,"_",sep=""),lob_names_9)]))
  }
  
  names(Macro_Zones_simu_results[[z]][["YELT_segment"]]) <- catfile_segment_granularity
  # [convergence study, unofficial seed disabled] names(Macro_Zones_simu_results_1[[z]][["YELT_segment"]]) <- catfile_segment_granularity_1
  # [convergence study, unofficial seed disabled] names(Macro_Zones_simu_results_2[[z]][["YELT_segment"]]) <- catfile_segment_granularity_2
  # [convergence study, unofficial seed disabled] names(Macro_Zones_simu_results_3[[z]][["YELT_segment"]]) <- catfile_segment_granularity_3
  # [convergence study, unofficial seed disabled] names(Macro_Zones_simu_results_4[[z]][["YELT_segment"]]) <- catfile_segment_granularity_4
  # [convergence study, unofficial seed disabled] names(Macro_Zones_simu_results_5[[z]][["YELT_segment"]]) <- catfile_segment_granularity_5
  # [convergence study, unofficial seed disabled] names(Macro_Zones_simu_results_6[[z]][["YELT_segment"]]) <- catfile_segment_granularity_6
  # [convergence study, unofficial seed disabled] names(Macro_Zones_simu_results_7[[z]][["YELT_segment"]]) <- catfile_segment_granularity_7
  # [convergence study, unofficial seed disabled] names(Macro_Zones_simu_results_8[[z]][["YELT_segment"]]) <- catfile_segment_granularity_8
  # [convergence study, unofficial seed disabled] names(Macro_Zones_simu_results_9[[z]][["YELT_segment"]]) <- catfile_segment_granularity_9
  
  # assess the Gross and Net results AEP
  yearly_sto <- zone_yelt[,.(Gross_AEP=sum(TOTAL_LOSS),Gross_OEP=max(TOTAL_LOSS)),keyby=.(YEAR)]
  # [convergence study, unofficial seed disabled] yearly_sto_1 <- zone_yelt_1[,.(Gross_AEP=sum(TOTAL_LOSS),Gross_OEP=max(TOTAL_LOSS)),keyby=.(YEAR)]
  # [convergence study, unofficial seed disabled] yearly_sto_2 <- zone_yelt_2[,.(Gross_AEP=sum(TOTAL_LOSS),Gross_OEP=max(TOTAL_LOSS)),keyby=.(YEAR)]
  # [convergence study, unofficial seed disabled] yearly_sto_3 <- zone_yelt_3[,.(Gross_AEP=sum(TOTAL_LOSS),Gross_OEP=max(TOTAL_LOSS)),keyby=.(YEAR)]
  # [convergence study, unofficial seed disabled] yearly_sto_4 <- zone_yelt_4[,.(Gross_AEP=sum(TOTAL_LOSS),Gross_OEP=max(TOTAL_LOSS)),keyby=.(YEAR)]
  # [convergence study, unofficial seed disabled] yearly_sto_5 <- zone_yelt_5[,.(Gross_AEP=sum(TOTAL_LOSS),Gross_OEP=max(TOTAL_LOSS)),keyby=.(YEAR)]
  # [convergence study, unofficial seed disabled] yearly_sto_6 <- zone_yelt_6[,.(Gross_AEP=sum(TOTAL_LOSS),Gross_OEP=max(TOTAL_LOSS)),keyby=.(YEAR)]
  # [convergence study, unofficial seed disabled] yearly_sto_7 <- zone_yelt_7[,.(Gross_AEP=sum(TOTAL_LOSS),Gross_OEP=max(TOTAL_LOSS)),keyby=.(YEAR)]
  # [convergence study, unofficial seed disabled] yearly_sto_8 <- zone_yelt_8[,.(Gross_AEP=sum(TOTAL_LOSS),Gross_OEP=max(TOTAL_LOSS)),keyby=.(YEAR)]
  # [convergence study, unofficial seed disabled] yearly_sto_9 <- zone_yelt_9[,.(Gross_AEP=sum(TOTAL_LOSS),Gross_OEP=max(TOTAL_LOSS)),keyby=.(YEAR)]
  
  yearly_sto <- setorder(yearly_sto,"Gross_AEP")
  # [convergence study, unofficial seed disabled] yearly_sto_1 <- setorder(yearly_sto_1,"Gross_AEP")
  # [convergence study, unofficial seed disabled] yearly_sto_2 <- setorder(yearly_sto_2,"Gross_AEP")
  # [convergence study, unofficial seed disabled] yearly_sto_3 <- setorder(yearly_sto_3,"Gross_AEP")
  # [convergence study, unofficial seed disabled] yearly_sto_4 <- setorder(yearly_sto_4,"Gross_AEP")
  # [convergence study, unofficial seed disabled] yearly_sto_5 <- setorder(yearly_sto_5,"Gross_AEP")
  # [convergence study, unofficial seed disabled] yearly_sto_6 <- setorder(yearly_sto_6,"Gross_AEP")
  # [convergence study, unofficial seed disabled] yearly_sto_7 <- setorder(yearly_sto_7,"Gross_AEP")
  # [convergence study, unofficial seed disabled] yearly_sto_8 <- setorder(yearly_sto_8,"Gross_AEP")
  # [convergence study, unofficial seed disabled] yearly_sto_9 <- setorder(yearly_sto_9,"Gross_AEP")
  
  yearly_sto_dwnzd <- yearly_sto[seq(from=0,to=n_trial,by=n_trial/catfile_target_size),]
  # [convergence study, unofficial seed disabled] yearly_sto_dwnzd_1 <- yearly_sto_1[seq(from=0,to=n_trial,by=n_trial/catfile_target_size),]
  # [convergence study, unofficial seed disabled] yearly_sto_dwnzd_2 <- yearly_sto_2[seq(from=0,to=n_trial,by=n_trial/catfile_target_size),]
  # [convergence study, unofficial seed disabled] yearly_sto_dwnzd_3 <- yearly_sto_3[seq(from=0,to=n_trial,by=n_trial/catfile_target_size),]
  # [convergence study, unofficial seed disabled] yearly_sto_dwnzd_4 <- yearly_sto_4[seq(from=0,to=n_trial,by=n_trial/catfile_target_size),]
  # [convergence study, unofficial seed disabled] yearly_sto_dwnzd_5 <- yearly_sto_5[seq(from=0,to=n_trial,by=n_trial/catfile_target_size),]
  # [convergence study, unofficial seed disabled] yearly_sto_dwnzd_6 <- yearly_sto_6[seq(from=0,to=n_trial,by=n_trial/catfile_target_size),]
  # [convergence study, unofficial seed disabled] yearly_sto_dwnzd_7 <- yearly_sto_7[seq(from=0,to=n_trial,by=n_trial/catfile_target_size),]
  # [convergence study, unofficial seed disabled] yearly_sto_dwnzd_8 <- yearly_sto_8[seq(from=0,to=n_trial,by=n_trial/catfile_target_size),]
  # [convergence study, unofficial seed disabled] yearly_sto_dwnzd_9 <- yearly_sto_9[seq(from=0,to=n_trial,by=n_trial/catfile_target_size),]
  
  # write fullsized/downsized simulation checks on AEP(aggregated view)
  l_tmp <- order(yearly_sto$Gross_AEP)[ceiling(n_trial*(1-1/RP))]
  tmp <- cbind(RP,Gross_AEP=yearly_sto[l_tmp,Gross_AEP])
  # [convergence study, unofficial seed disabled] l_tmp_1 <- order(yearly_sto_1$Gross_AEP)[ceiling(n_trial*(1-1/RP))]
  # [convergence study, unofficial seed disabled] tmp_1 <- cbind(RP,Gross_AEP=yearly_sto_1[l_tmp_1,Gross_AEP])
  # [convergence study, unofficial seed disabled] l_tmp_2 <- order(yearly_sto_2$Gross_AEP)[ceiling(n_trial*(1-1/RP))]
  # [convergence study, unofficial seed disabled] tmp_2 <- cbind(RP,Gross_AEP=yearly_sto_2[l_tmp_2,Gross_AEP])
  # [convergence study, unofficial seed disabled] l_tmp_3 <- order(yearly_sto_3$Gross_AEP)[ceiling(n_trial*(1-1/RP))]
  # [convergence study, unofficial seed disabled] tmp_3 <- cbind(RP,Gross_AEP=yearly_sto_3[l_tmp_3,Gross_AEP])
  # [convergence study, unofficial seed disabled] l_tmp_4 <- order(yearly_sto_4$Gross_AEP)[ceiling(n_trial*(1-1/RP))]
  # [convergence study, unofficial seed disabled] tmp_4 <- cbind(RP,Gross_AEP=yearly_sto_4[l_tmp_4,Gross_AEP])
  # [convergence study, unofficial seed disabled] l_tmp_5 <- order(yearly_sto_5$Gross_AEP)[ceiling(n_trial*(1-1/RP))]
  # [convergence study, unofficial seed disabled] tmp_5 <- cbind(RP,Gross_AEP=yearly_sto_5[l_tmp_5,Gross_AEP])
  # [convergence study, unofficial seed disabled] l_tmp_6 <- order(yearly_sto_6$Gross_AEP)[ceiling(n_trial*(1-1/RP))]
  # [convergence study, unofficial seed disabled] tmp_6 <- cbind(RP,Gross_AEP=yearly_sto_6[l_tmp_6,Gross_AEP])
  # [convergence study, unofficial seed disabled] l_tmp_7 <- order(yearly_sto_7$Gross_AEP)[ceiling(n_trial*(1-1/RP))]
  # [convergence study, unofficial seed disabled] tmp_7 <- cbind(RP,Gross_AEP=yearly_sto_7[l_tmp_7,Gross_AEP])
  # [convergence study, unofficial seed disabled] l_tmp_8 <- order(yearly_sto_8$Gross_AEP)[ceiling(n_trial*(1-1/RP))]
  # [convergence study, unofficial seed disabled] tmp_8 <- cbind(RP,Gross_AEP=yearly_sto_8[l_tmp_8,Gross_AEP])
  # [convergence study, unofficial seed disabled] l_tmp_9 <- order(yearly_sto_9$Gross_AEP)[ceiling(n_trial*(1-1/RP))]
  # [convergence study, unofficial seed disabled] tmp_9 <- cbind(RP,Gross_AEP=yearly_sto_9[l_tmp_9,Gross_AEP])
  
  l_tmp <- order(yearly_sto_dwnzd$Gross_AEP)[ceiling(catfile_target_size*(1-1/RP))]
  tmp <- cbind(tmp,Gross_AEP_dwnzd=yearly_sto_dwnzd[l_tmp,Gross_AEP])
  # [convergence study, unofficial seed disabled] l_tmp_1 <- order(yearly_sto_dwnzd_1$Gross_AEP)[ceiling(catfile_target_size*(1-1/RP))]
  # [convergence study, unofficial seed disabled] tmp_1 <- cbind(tmp_1,Gross_AEP_dwnzd=yearly_sto_dwnzd_1[l_tmp_1,Gross_AEP])
  # [convergence study, unofficial seed disabled] l_tmp_2 <- order(yearly_sto_dwnzd_2$Gross_AEP)[ceiling(catfile_target_size*(1-1/RP))]
  # [convergence study, unofficial seed disabled] tmp_2 <- cbind(tmp_2,Gross_AEP_dwnzd=yearly_sto_dwnzd_2[l_tmp_2,Gross_AEP])
  # [convergence study, unofficial seed disabled] l_tmp_3 <- order(yearly_sto_dwnzd_3$Gross_AEP)[ceiling(catfile_target_size*(1-1/RP))]
  # [convergence study, unofficial seed disabled] tmp_3 <- cbind(tmp_3,Gross_AEP_dwnzd=yearly_sto_dwnzd_3[l_tmp_3,Gross_AEP])
  # [convergence study, unofficial seed disabled] l_tmp_4 <- order(yearly_sto_dwnzd_4$Gross_AEP)[ceiling(catfile_target_size*(1-1/RP))]
  # [convergence study, unofficial seed disabled] tmp_4 <- cbind(tmp_4,Gross_AEP_dwnzd=yearly_sto_dwnzd_4[l_tmp_4,Gross_AEP])
  # [convergence study, unofficial seed disabled] l_tmp_5 <- order(yearly_sto_dwnzd_5$Gross_AEP)[ceiling(catfile_target_size*(1-1/RP))]
  # [convergence study, unofficial seed disabled] tmp_5 <- cbind(tmp_5,Gross_AEP_dwnzd=yearly_sto_dwnzd_5[l_tmp_5,Gross_AEP])
  # [convergence study, unofficial seed disabled] l_tmp_6 <- order(yearly_sto_dwnzd_6$Gross_AEP)[ceiling(catfile_target_size*(1-1/RP))]
  # [convergence study, unofficial seed disabled] tmp_6 <- cbind(tmp_6,Gross_AEP_dwnzd=yearly_sto_dwnzd_6[l_tmp_6,Gross_AEP])
  # [convergence study, unofficial seed disabled] l_tmp_7 <- order(yearly_sto_dwnzd_7$Gross_AEP)[ceiling(catfile_target_size*(1-1/RP))]
  # [convergence study, unofficial seed disabled] tmp_7 <- cbind(tmp_7,Gross_AEP_dwnzd=yearly_sto_dwnzd_7[l_tmp_7,Gross_AEP])
  # [convergence study, unofficial seed disabled] l_tmp_8 <- order(yearly_sto_dwnzd_8$Gross_AEP)[ceiling(catfile_target_size*(1-1/RP))]
  # [convergence study, unofficial seed disabled] tmp_8 <- cbind(tmp_8,Gross_AEP_dwnzd=yearly_sto_dwnzd_8[l_tmp_8,Gross_AEP])
  # [convergence study, unofficial seed disabled] l_tmp_9 <- order(yearly_sto_dwnzd_9$Gross_AEP)[ceiling(catfile_target_size*(1-1/RP))]
  # [convergence study, unofficial seed disabled] tmp_9 <- cbind(tmp_9,Gross_AEP_dwnzd=yearly_sto_dwnzd_9[l_tmp_9,Gross_AEP])
  
  tmp <- rbind(tmp,c("PP_mean",mean(yearly_sto$Gross_AEP),mean(yearly_sto_dwnzd$Gross_AEP)))
  tmp <- rbind(tmp,c("PP_sd",sd(yearly_sto$Gross_AEP),sd(yearly_sto_dwnzd$Gross_AEP)))
  # [convergence study, unofficial seed disabled] tmp_1 <- rbind(tmp_1,c("PP_mean",mean(yearly_sto_1$Gross_AEP),mean(yearly_sto_dwnzd_1$Gross_AEP)))
  # [convergence study, unofficial seed disabled] tmp_1 <- rbind(tmp_1,c("PP_sd",sd(yearly_sto_1$Gross_AEP),sd(yearly_sto_dwnzd_1$Gross_AEP)))
  # [convergence study, unofficial seed disabled] tmp_2 <- rbind(tmp_2,c("PP_mean",mean(yearly_sto_2$Gross_AEP),mean(yearly_sto_dwnzd_2$Gross_AEP)))
  # [convergence study, unofficial seed disabled] tmp_2 <- rbind(tmp_2,c("PP_sd",sd(yearly_sto_2$Gross_AEP),sd(yearly_sto_dwnzd_2$Gross_AEP)))
  # [convergence study, unofficial seed disabled] tmp_3 <- rbind(tmp_3,c("PP_mean",mean(yearly_sto_3$Gross_AEP),mean(yearly_sto_dwnzd_3$Gross_AEP)))
  # [convergence study, unofficial seed disabled] tmp_3 <- rbind(tmp_3,c("PP_sd",sd(yearly_sto_3$Gross_AEP),sd(yearly_sto_dwnzd_3$Gross_AEP)))
  # [convergence study, unofficial seed disabled] tmp_4 <- rbind(tmp_4,c("PP_mean",mean(yearly_sto_4$Gross_AEP),mean(yearly_sto_dwnzd_4$Gross_AEP)))
  # [convergence study, unofficial seed disabled] tmp_4 <- rbind(tmp_4,c("PP_sd",sd(yearly_sto_4$Gross_AEP),sd(yearly_sto_dwnzd_4$Gross_AEP)))
  # [convergence study, unofficial seed disabled] tmp_5 <- rbind(tmp_5,c("PP_mean",mean(yearly_sto_5$Gross_AEP),mean(yearly_sto_dwnzd_5$Gross_AEP)))
  # [convergence study, unofficial seed disabled] tmp_5 <- rbind(tmp_5,c("PP_sd",sd(yearly_sto_5$Gross_AEP),sd(yearly_sto_dwnzd_5$Gross_AEP)))
  # [convergence study, unofficial seed disabled] tmp_6 <- rbind(tmp_6,c("PP_mean",mean(yearly_sto_6$Gross_AEP),mean(yearly_sto_dwnzd_6$Gross_AEP)))
  # [convergence study, unofficial seed disabled] tmp_6 <- rbind(tmp_6,c("PP_sd",sd(yearly_sto_6$Gross_AEP),sd(yearly_sto_dwnzd_6$Gross_AEP)))
  # [convergence study, unofficial seed disabled] tmp_7 <- rbind(tmp_7,c("PP_mean",mean(yearly_sto_7$Gross_AEP),mean(yearly_sto_dwnzd_7$Gross_AEP)))
  # [convergence study, unofficial seed disabled] tmp_7 <- rbind(tmp_7,c("PP_sd",sd(yearly_sto_7$Gross_AEP),sd(yearly_sto_dwnzd_7$Gross_AEP)))
  # [convergence study, unofficial seed disabled] tmp_8 <- rbind(tmp_8,c("PP_mean",mean(yearly_sto_8$Gross_AEP),mean(yearly_sto_dwnzd_8$Gross_AEP)))
  # [convergence study, unofficial seed disabled] tmp_8 <- rbind(tmp_8,c("PP_sd",sd(yearly_sto_8$Gross_AEP),sd(yearly_sto_dwnzd_8$Gross_AEP)))
  # [convergence study, unofficial seed disabled] tmp_9 <- rbind(tmp_9,c("PP_mean",mean(yearly_sto_9$Gross_AEP),mean(yearly_sto_dwnzd_9$Gross_AEP)))
  # [convergence study, unofficial seed disabled] tmp_9 <- rbind(tmp_9,c("PP_sd",sd(yearly_sto_9$Gross_AEP),sd(yearly_sto_dwnzd_9$Gross_AEP)))
  
  tmp <- data.table(tmp)
  # [convergence study, unofficial seed disabled] tmp_1 <- data.table(tmp_1)
  # [convergence study, unofficial seed disabled] tmp_2 <- data.table(tmp_2)
  # [convergence study, unofficial seed disabled] tmp_3 <- data.table(tmp_3)
  # [convergence study, unofficial seed disabled] tmp_4 <- data.table(tmp_4)
  # [convergence study, unofficial seed disabled] tmp_5 <- data.table(tmp_5)
  # [convergence study, unofficial seed disabled] tmp_6 <- data.table(tmp_6)
  # [convergence study, unofficial seed disabled] tmp_7 <- data.table(tmp_7)
  # [convergence study, unofficial seed disabled] tmp_8 <- data.table(tmp_8)
  # [convergence study, unofficial seed disabled] tmp_9 <- data.table(tmp_9)
  
  tmp$Gross_AEP <- as.numeric(tmp$Gross_AEP)
  tmp$Gross_AEP_dwnzd <- as.numeric(tmp$Gross_AEP_dwnzd)
  # [convergence study, unofficial seed disabled] tmp_1$Gross_AEP <- as.numeric(tmp_1$Gross_AEP)
  # [convergence study, unofficial seed disabled] tmp_1$Gross_AEP_dwnzd <- as.numeric(tmp_1$Gross_AEP_dwnzd)
  # [convergence study, unofficial seed disabled] tmp_2$Gross_AEP <- as.numeric(tmp_2$Gross_AEP)
  # [convergence study, unofficial seed disabled] tmp_2$Gross_AEP_dwnzd <- as.numeric(tmp_2$Gross_AEP_dwnzd)
  # [convergence study, unofficial seed disabled] tmp_3$Gross_AEP <- as.numeric(tmp_3$Gross_AEP)
  # [convergence study, unofficial seed disabled] tmp_3$Gross_AEP_dwnzd <- as.numeric(tmp_3$Gross_AEP_dwnzd)
  # [convergence study, unofficial seed disabled] tmp_4$Gross_AEP <- as.numeric(tmp_4$Gross_AEP)
  # [convergence study, unofficial seed disabled] tmp_4$Gross_AEP_dwnzd <- as.numeric(tmp_4$Gross_AEP_dwnzd)
  # [convergence study, unofficial seed disabled] tmp_5$Gross_AEP <- as.numeric(tmp_5$Gross_AEP)
  # [convergence study, unofficial seed disabled] tmp_5$Gross_AEP_dwnzd <- as.numeric(tmp_5$Gross_AEP_dwnzd)
  # [convergence study, unofficial seed disabled] tmp_6$Gross_AEP <- as.numeric(tmp_6$Gross_AEP)
  # [convergence study, unofficial seed disabled] tmp_6$Gross_AEP_dwnzd <- as.numeric(tmp_6$Gross_AEP_dwnzd)
  # [convergence study, unofficial seed disabled] tmp_7$Gross_AEP <- as.numeric(tmp_7$Gross_AEP)
  # [convergence study, unofficial seed disabled] tmp_7$Gross_AEP_dwnzd <- as.numeric(tmp_7$Gross_AEP_dwnzd)
  # [convergence study, unofficial seed disabled] tmp_8$Gross_AEP <- as.numeric(tmp_8$Gross_AEP)
  # [convergence study, unofficial seed disabled] tmp_8$Gross_AEP_dwnzd <- as.numeric(tmp_8$Gross_AEP_dwnzd)
  # [convergence study, unofficial seed disabled] tmp_9$Gross_AEP <- as.numeric(tmp_9$Gross_AEP)
  # [convergence study, unofficial seed disabled] tmp_9$Gross_AEP_dwnzd <- as.numeric(tmp_9$Gross_AEP_dwnzd)
  
  # For AoC : only save it for Central run
  if(id_run == "Central"){
    write.csv(tmp, file=paste(path_dwzd_tmp,"/",z,"_Final_YELT_Complete_simulation_downsizing_convergence.csv",sep=""),row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] write.csv(tmp_1, file=paste(path_dwzd_tmp,"/",z,"_Final_YELT_Complete_simulation_downsizing_convergence_1.csv",sep=""),row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] write.csv(tmp_2, file=paste(path_dwzd_tmp,"/",z,"_Final_YELT_Complete_simulation_downsizing_convergence_2.csv",sep=""),row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] write.csv(tmp_3, file=paste(path_dwzd_tmp,"/",z,"_Final_YELT_Complete_simulation_downsizing_convergence_3.csv",sep=""),row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] write.csv(tmp_4, file=paste(path_dwzd_tmp,"/",z,"_Final_YELT_Complete_simulation_downsizing_convergence_4.csv",sep=""),row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] write.csv(tmp_5, file=paste(path_dwzd_tmp,"/",z,"_Final_YELT_Complete_simulation_downsizing_convergence_5.csv",sep=""),row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] write.csv(tmp_6, file=paste(path_dwzd_tmp,"/",z,"_Final_YELT_Complete_simulation_downsizing_convergence_6.csv",sep=""),row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] write.csv(tmp_7, file=paste(path_dwzd_tmp,"/",z,"_Final_YELT_Complete_simulation_downsizing_convergence_7.csv",sep=""),row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] write.csv(tmp_8, file=paste(path_dwzd_tmp,"/",z,"_Final_YELT_Complete_simulation_downsizing_convergence_8.csv",sep=""),row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] write.csv(tmp_9, file=paste(path_dwzd_tmp,"/",z,"_Final_YELT_Complete_simulation_downsizing_convergence_9.csv",sep=""),row.names=FALSE,quote=FALSE)
  }

  # loop on Segment to write segments downsized final catfiles
  year_dwnzd <- sort(yearly_sto_dwnzd$YEAR)
  # [convergence study, unofficial seed disabled] year_dwnzd_1 <- sort(yearly_sto_dwnzd_1$YEAR)
  # [convergence study, unofficial seed disabled] year_dwnzd_2 <- sort(yearly_sto_dwnzd_2$YEAR)
  # [convergence study, unofficial seed disabled] year_dwnzd_3 <- sort(yearly_sto_dwnzd_3$YEAR)
  # [convergence study, unofficial seed disabled] year_dwnzd_4 <- sort(yearly_sto_dwnzd_4$YEAR)
  # [convergence study, unofficial seed disabled] year_dwnzd_5 <- sort(yearly_sto_dwnzd_5$YEAR)
  # [convergence study, unofficial seed disabled] year_dwnzd_6 <- sort(yearly_sto_dwnzd_6$YEAR)
  # [convergence study, unofficial seed disabled] year_dwnzd_7 <- sort(yearly_sto_dwnzd_7$YEAR)
  # [convergence study, unofficial seed disabled] year_dwnzd_8 <- sort(yearly_sto_dwnzd_8$YEAR)
  # [convergence study, unofficial seed disabled] year_dwnzd_9 <- sort(yearly_sto_dwnzd_9$YEAR)
  
  #create catfile used for the result report
  Macro_Zones_simu_results_reporting[[z]] <- Macro_Zones_simu_results[[z]][["YELT_data"]][YEAR %in% year_dwnzd,]
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_reporting_1[[z]] <- Macro_Zones_simu_results_1[[z]][["YELT_data"]][YEAR %in% year_dwnzd_1,]
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_reporting_2[[z]] <- Macro_Zones_simu_results_2[[z]][["YELT_data"]][YEAR %in% year_dwnzd_2,]
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_reporting_3[[z]] <- Macro_Zones_simu_results_3[[z]][["YELT_data"]][YEAR %in% year_dwnzd_3,]
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_reporting_4[[z]] <- Macro_Zones_simu_results_4[[z]][["YELT_data"]][YEAR %in% year_dwnzd_4,]
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_reporting_5[[z]] <- Macro_Zones_simu_results_5[[z]][["YELT_data"]][YEAR %in% year_dwnzd_5,]
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_reporting_6[[z]] <- Macro_Zones_simu_results_6[[z]][["YELT_data"]][YEAR %in% year_dwnzd_6,]
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_reporting_7[[z]] <- Macro_Zones_simu_results_7[[z]][["YELT_data"]][YEAR %in% year_dwnzd_7,]
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_reporting_8[[z]] <- Macro_Zones_simu_results_8[[z]][["YELT_data"]][YEAR %in% year_dwnzd_8,]
  # [convergence study, unofficial seed disabled] Macro_Zones_simu_results_reporting_9[[z]] <- Macro_Zones_simu_results_9[[z]][["YELT_data"]][YEAR %in% year_dwnzd_9,]
  
  #create catfile without segment split, only saved for central run
  
  # For AoC : only save it for Central run
  if(id_run == "Central"){
    tmp_lob_names_seg <- setdiff(colnames(Macro_Zones_simu_results[[z]]$YELT_data),c("EVENTID","YEAR","TOTAL_LOSS","LON","LAT","TNT","AREA"))
    # [convergence study, unofficial seed disabled] tmp_lob_names_seg_1 <- setdiff(colnames(Macro_Zones_simu_results_1[[z]]$YELT_data),c("EVENTID","YEAR","TOTAL_LOSS","LON","LAT","TNT","AREA"))
    # [convergence study, unofficial seed disabled] tmp_lob_names_seg_2 <- setdiff(colnames(Macro_Zones_simu_results_2[[z]]$YELT_data),c("EVENTID","YEAR","TOTAL_LOSS","LON","LAT","TNT","AREA"))
    # [convergence study, unofficial seed disabled] tmp_lob_names_seg_3 <- setdiff(colnames(Macro_Zones_simu_results_3[[z]]$YELT_data),c("EVENTID","YEAR","TOTAL_LOSS","LON","LAT","TNT","AREA"))
    # [convergence study, unofficial seed disabled] tmp_lob_names_seg_4 <- setdiff(colnames(Macro_Zones_simu_results_4[[z]]$YELT_data),c("EVENTID","YEAR","TOTAL_LOSS","LON","LAT","TNT","AREA"))
    # [convergence study, unofficial seed disabled] tmp_lob_names_seg_5 <- setdiff(colnames(Macro_Zones_simu_results_5[[z]]$YELT_data),c("EVENTID","YEAR","TOTAL_LOSS","LON","LAT","TNT","AREA"))
    # [convergence study, unofficial seed disabled] tmp_lob_names_seg_6 <- setdiff(colnames(Macro_Zones_simu_results_6[[z]]$YELT_data),c("EVENTID","YEAR","TOTAL_LOSS","LON","LAT","TNT","AREA"))
    # [convergence study, unofficial seed disabled] tmp_lob_names_seg_7 <- setdiff(colnames(Macro_Zones_simu_results_7[[z]]$YELT_data),c("EVENTID","YEAR","TOTAL_LOSS","LON","LAT","TNT","AREA"))
    # [convergence study, unofficial seed disabled] tmp_lob_names_seg_8 <- setdiff(colnames(Macro_Zones_simu_results_8[[z]]$YELT_data),c("EVENTID","YEAR","TOTAL_LOSS","LON","LAT","TNT","AREA"))
    # [convergence study, unofficial seed disabled] tmp_lob_names_seg_9 <- setdiff(colnames(Macro_Zones_simu_results_9[[z]]$YELT_data),c("EVENTID","YEAR","TOTAL_LOSS","LON","LAT","TNT","AREA"))
    
    unique_tmp_lob_names_seg <- unique(unlist(lapply(strsplit(tmp_lob_names_seg,split="_"),function(l){l[2]})))
    # [convergence study, unofficial seed disabled] unique_tmp_lob_names_seg_1 <- unique(unlist(lapply(strsplit(tmp_lob_names_seg_1,split="_"),function(l){l[2]})))
    # [convergence study, unofficial seed disabled] unique_tmp_lob_names_seg_2 <- unique(unlist(lapply(strsplit(tmp_lob_names_seg_2,split="_"),function(l){l[2]})))
    # [convergence study, unofficial seed disabled] unique_tmp_lob_names_seg_3 <- unique(unlist(lapply(strsplit(tmp_lob_names_seg_3,split="_"),function(l){l[2]})))
    # [convergence study, unofficial seed disabled] unique_tmp_lob_names_seg_4 <- unique(unlist(lapply(strsplit(tmp_lob_names_seg_4,split="_"),function(l){l[2]})))
    # [convergence study, unofficial seed disabled] unique_tmp_lob_names_seg_5 <- unique(unlist(lapply(strsplit(tmp_lob_names_seg_5,split="_"),function(l){l[2]})))
    # [convergence study, unofficial seed disabled] unique_tmp_lob_names_seg_6 <- unique(unlist(lapply(strsplit(tmp_lob_names_seg_6,split="_"),function(l){l[2]})))
    # [convergence study, unofficial seed disabled] unique_tmp_lob_names_seg_7 <- unique(unlist(lapply(strsplit(tmp_lob_names_seg_7,split="_"),function(l){l[2]})))
    # [convergence study, unofficial seed disabled] unique_tmp_lob_names_seg_8 <- unique(unlist(lapply(strsplit(tmp_lob_names_seg_8,split="_"),function(l){l[2]})))
    # [convergence study, unofficial seed disabled] unique_tmp_lob_names_seg_9 <- unique(unlist(lapply(strsplit(tmp_lob_names_seg_9,split="_"),function(l){l[2]})))
    
    tmp <- paste("MM",entity_name,entity_name,peril_type,peril_type,"000000",local_currency,sep="_")
    
    tmp_catfile_segment <- catfile_segment(catfile=Macro_Zones_simu_results_reporting[[z]], unique_lobs_name=unique_tmp_lob_names_seg, start_ev=start_event_id)
    # [convergence study, unofficial seed disabled] tmp_catfile_segment_1 <- catfile_segment(catfile=Macro_Zones_simu_results_reporting_1[[z]], unique_lobs_name=unique_tmp_lob_names_seg_1, start_ev=start_event_id)
    # [convergence study, unofficial seed disabled] tmp_catfile_segment_2 <- catfile_segment(catfile=Macro_Zones_simu_results_reporting_2[[z]], unique_lobs_name=unique_tmp_lob_names_seg_2, start_ev=start_event_id)
    # [convergence study, unofficial seed disabled] tmp_catfile_segment_3 <- catfile_segment(catfile=Macro_Zones_simu_results_reporting_3[[z]], unique_lobs_name=unique_tmp_lob_names_seg_3, start_ev=start_event_id)
    # [convergence study, unofficial seed disabled] tmp_catfile_segment_4 <- catfile_segment(catfile=Macro_Zones_simu_results_reporting_4[[z]], unique_lobs_name=unique_tmp_lob_names_seg_4, start_ev=start_event_id)
    # [convergence study, unofficial seed disabled] tmp_catfile_segment_5 <- catfile_segment(catfile=Macro_Zones_simu_results_reporting_5[[z]], unique_lobs_name=unique_tmp_lob_names_seg_5, start_ev=start_event_id)
    # [convergence study, unofficial seed disabled] tmp_catfile_segment_6 <- catfile_segment(catfile=Macro_Zones_simu_results_reporting_6[[z]], unique_lobs_name=unique_tmp_lob_names_seg_6, start_ev=start_event_id)
    # [convergence study, unofficial seed disabled] tmp_catfile_segment_7 <- catfile_segment(catfile=Macro_Zones_simu_results_reporting_7[[z]], unique_lobs_name=unique_tmp_lob_names_seg_7, start_ev=start_event_id)
    # [convergence study, unofficial seed disabled] tmp_catfile_segment_8 <- catfile_segment(catfile=Macro_Zones_simu_results_reporting_8[[z]], unique_lobs_name=unique_tmp_lob_names_seg_8, start_ev=start_event_id)
    # [convergence study, unofficial seed disabled] tmp_catfile_segment_9 <- catfile_segment(catfile=Macro_Zones_simu_results_reporting_9[[z]], unique_lobs_name=unique_tmp_lob_names_seg_9, start_ev=start_event_id)
    
    fwrite(tmp_catfile_segment, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_","no_segment",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
    fwrite(tmp_catfile_segment, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_","no_segment",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_catfile_segment_1, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_","no_segment_1",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_catfile_segment_1, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_","no_segment_1",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_catfile_segment_2, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_","no_segment_2",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_catfile_segment_2, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_","no_segment_2",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_catfile_segment_3, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_","no_segment_3",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_catfile_segment_3, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_","no_segment_3",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_catfile_segment_4, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_","no_segment_4",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_catfile_segment_4, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_","no_segment_4",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_catfile_segment_5, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_","no_segment_5",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_catfile_segment_5, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_","no_segment_5",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_catfile_segment_6, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_","no_segment_6",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_catfile_segment_6, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_","no_segment_6",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_catfile_segment_7, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_","no_segment_7",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_catfile_segment_7, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_","no_segment_7",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_catfile_segment_8, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_","no_segment_8",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_catfile_segment_8, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_","no_segment_8",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_catfile_segment_9, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_","no_segment_9",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(tmp_catfile_segment_9, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_","no_segment_9",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
  }

  print("Writing downsized catfiles...")
  
  for (segment in catfile_segment_granularity){
    
    tmp_names <- Macro_Zones_simu_results[[z]][["YELT_segment"]][[segment]]
    segment_dwnzd_yelt <- Macro_Zones_simu_results[[z]][["YELT_data"]][YEAR %in% year_dwnzd, c(..base_names, ..tmp_names)]
    
    segment_dwnzd_yelt$EVENTID <- start_event_id:(nrow(segment_dwnzd_yelt)+start_event_id-1)-1
    segment_dwnzd_yelt$YEAR <- rep.int(x=1:catfile_target_size, times=as.numeric(table(segment_dwnzd_yelt$YEAR)))
    
    segment_nonnull_lobs <- colnames(segment_dwnzd_yelt[, ..tmp_names])[colSums(segment_dwnzd_yelt[, ..tmp_names])>0]
    segment_nonnull_events <- rowSums(segment_dwnzd_yelt[, ..tmp_names])>0
    
    if (length(segment_nonnull_lobs)>0){
      
      segment_dwnzd_yelt <- segment_dwnzd_yelt[segment_nonnull_events, c(..base_names, ..segment_nonnull_lobs)]
      
      tmp <- paste("MM",entity_name,entity_name,peril_type,peril_type,"000000",local_currency,sep="_")
      
      # For AoC : only save it for Central run
      if(id_run == "Central"){
        fwrite(segment_dwnzd_yelt, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_",segment,".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
        fwrite(segment_dwnzd_yelt, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_",segment,".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
      }
    }
  }

  # [convergence study, unofficial seed disabled] for (segment in catfile_segment_granularity_1){
    
      # [convergence study, unofficial seed disabled] tmp_names_1 <- Macro_Zones_simu_results_1[[z]][["YELT_segment"]][[segment]]
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_1 <- Macro_Zones_simu_results_1[[z]][["YELT_data"]][YEAR %in% year_dwnzd_1, c(..base_names, ..tmp_names_1)]
      
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_1$EVENTID <- start_event_id:(nrow(segment_dwnzd_yelt_1)+start_event_id-1)-1
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_1$YEAR <- rep.int(x=1:catfile_target_size, times=as.numeric(table(segment_dwnzd_yelt_1$YEAR)))
      
      # [convergence study, unofficial seed disabled] segment_nonnull_lobs_1 <- colnames(segment_dwnzd_yelt_1[, ..tmp_names_1])[colSums(segment_dwnzd_yelt_1[, ..tmp_names_1])>0]
      # [convergence study, unofficial seed disabled] segment_nonnull_events_1 <- rowSums(segment_dwnzd_yelt_1[, ..tmp_names_1])>0
      
      # [convergence study, unofficial seed disabled] if (length(segment_nonnull_lobs_1)>0){
        
        # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_1 <- segment_dwnzd_yelt_1[segment_nonnull_events_1, c(..base_names, ..segment_nonnull_lobs_1)]
        
        # [convergence study, unofficial seed disabled] tmp <- paste("MM",entity_name,entity_name,peril_type,peril_type,"000000",local_currency,sep="_")
        
        # [convergence study, unofficial seed disabled] # For AoC : only save it for Central run
        # [convergence study, unofficial seed disabled] if(id_run == "Central"){
          # [convergence study, unofficial seed disabled] fwrite(segment_dwnzd_yelt_1, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_",segment,"_1",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
          # [convergence study, unofficial seed disabled] fwrite(segment_dwnzd_yelt_1, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_",segment,"_1",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
        # [convergence study, unofficial seed disabled] }
      # [convergence study, unofficial seed disabled] }
  # [convergence study, unofficial seed disabled] }

  # [convergence study, unofficial seed disabled] for (segment in catfile_segment_granularity_2){
    
      # [convergence study, unofficial seed disabled] tmp_names_2 <- Macro_Zones_simu_results_2[[z]][["YELT_segment"]][[segment]]
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_2 <- Macro_Zones_simu_results_2[[z]][["YELT_data"]][YEAR %in% year_dwnzd_2, c(..base_names, ..tmp_names_2)]
      
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_2$EVENTID <- start_event_id:(nrow(segment_dwnzd_yelt_2)+start_event_id-1)-1
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_2$YEAR <- rep.int(x=1:catfile_target_size, times=as.numeric(table(segment_dwnzd_yelt_2$YEAR)))
      
      # [convergence study, unofficial seed disabled] segment_nonnull_lobs_2 <- colnames(segment_dwnzd_yelt_2[, ..tmp_names_2])[colSums(segment_dwnzd_yelt_2[, ..tmp_names_2])>0]
      # [convergence study, unofficial seed disabled] segment_nonnull_events_2 <- rowSums(segment_dwnzd_yelt_2[, ..tmp_names_2])>0
      
      # [convergence study, unofficial seed disabled] if (length(segment_nonnull_lobs_2)>0){
        
        # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_2 <- segment_dwnzd_yelt_2[segment_nonnull_events_2, c(..base_names, ..segment_nonnull_lobs_2)]
        
        # [convergence study, unofficial seed disabled] tmp <- paste("MM",entity_name,entity_name,peril_type,peril_type,"000000",local_currency,sep="_")
        
        # [convergence study, unofficial seed disabled] # For AoC : only save it for Central run
        # [convergence study, unofficial seed disabled] if(id_run == "Central"){
          # [convergence study, unofficial seed disabled] fwrite(segment_dwnzd_yelt_2, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_",segment,"_2",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
          # [convergence study, unofficial seed disabled] fwrite(segment_dwnzd_yelt_2, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_",segment,"_2",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
        # [convergence study, unofficial seed disabled] }
      # [convergence study, unofficial seed disabled] }
  # [convergence study, unofficial seed disabled] }

  # [convergence study, unofficial seed disabled] for (segment in catfile_segment_granularity_3){
    
      # [convergence study, unofficial seed disabled] tmp_names_3 <- Macro_Zones_simu_results_3[[z]][["YELT_segment"]][[segment]]
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_3 <- Macro_Zones_simu_results_3[[z]][["YELT_data"]][YEAR %in% year_dwnzd_3, c(..base_names, ..tmp_names_3)]
      
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_3$EVENTID <- start_event_id:(nrow(segment_dwnzd_yelt_3)+start_event_id-1)-1
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_3$YEAR <- rep.int(x=1:catfile_target_size, times=as.numeric(table(segment_dwnzd_yelt_3$YEAR)))
      
      # [convergence study, unofficial seed disabled] segment_nonnull_lobs_3 <- colnames(segment_dwnzd_yelt_3[, ..tmp_names_3])[colSums(segment_dwnzd_yelt_3[, ..tmp_names_3])>0]
      # [convergence study, unofficial seed disabled] segment_nonnull_events_3 <- rowSums(segment_dwnzd_yelt_3[, ..tmp_names_3])>0
      
      # [convergence study, unofficial seed disabled] if (length(segment_nonnull_lobs_3)>0){
        
        # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_3 <- segment_dwnzd_yelt_3[segment_nonnull_events_3, c(..base_names, ..segment_nonnull_lobs_3)]
        
        # [convergence study, unofficial seed disabled] tmp <- paste("MM",entity_name,entity_name,peril_type,peril_type,"000000",local_currency,sep="_")
        
        # [convergence study, unofficial seed disabled] # For AoC : only save it for Central run
        # [convergence study, unofficial seed disabled] if(id_run == "Central"){
          # [convergence study, unofficial seed disabled] fwrite(segment_dwnzd_yelt_3, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_",segment,"_3",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
          # [convergence study, unofficial seed disabled] fwrite(segment_dwnzd_yelt_3, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_",segment,"_3",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
        # [convergence study, unofficial seed disabled] }
      # [convergence study, unofficial seed disabled] }
  # [convergence study, unofficial seed disabled] }

  # [convergence study, unofficial seed disabled] for (segment in catfile_segment_granularity_4){
    
      # [convergence study, unofficial seed disabled] tmp_names_4 <- Macro_Zones_simu_results_4[[z]][["YELT_segment"]][[segment]]
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_4 <- Macro_Zones_simu_results_4[[z]][["YELT_data"]][YEAR %in% year_dwnzd_4, c(..base_names, ..tmp_names_4)]
      
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_4$EVENTID <- start_event_id:(nrow(segment_dwnzd_yelt_4)+start_event_id-1)-1
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_4$YEAR <- rep.int(x=1:catfile_target_size, times=as.numeric(table(segment_dwnzd_yelt_4$YEAR)))
      
      # [convergence study, unofficial seed disabled] segment_nonnull_lobs_4 <- colnames(segment_dwnzd_yelt_4[, ..tmp_names_4])[colSums(segment_dwnzd_yelt_4[, ..tmp_names_4])>0]
      # [convergence study, unofficial seed disabled] segment_nonnull_events_4 <- rowSums(segment_dwnzd_yelt_4[, ..tmp_names_4])>0
      
      # [convergence study, unofficial seed disabled] if (length(segment_nonnull_lobs_4)>0){
        
        # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_4 <- segment_dwnzd_yelt_4[segment_nonnull_events_4, c(..base_names, ..segment_nonnull_lobs_4)]
        
        # [convergence study, unofficial seed disabled] tmp <- paste("MM",entity_name,entity_name,peril_type,peril_type,"000000",local_currency,sep="_")
        
        # [convergence study, unofficial seed disabled] # For AoC : only save it for Central run
        # [convergence study, unofficial seed disabled] if(id_run == "Central"){
          # [convergence study, unofficial seed disabled] fwrite(segment_dwnzd_yelt_4, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_",segment,"_4",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
          # [convergence study, unofficial seed disabled] fwrite(segment_dwnzd_yelt_4, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_",segment,"_4",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
        # [convergence study, unofficial seed disabled] }
      # [convergence study, unofficial seed disabled] }
  # [convergence study, unofficial seed disabled] }

  # [convergence study, unofficial seed disabled] for (segment in catfile_segment_granularity_5){
    
      # [convergence study, unofficial seed disabled] tmp_names_5 <- Macro_Zones_simu_results_5[[z]][["YELT_segment"]][[segment]]
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_5 <- Macro_Zones_simu_results_5[[z]][["YELT_data"]][YEAR %in% year_dwnzd_5, c(..base_names, ..tmp_names_5)]
      
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_5$EVENTID <- start_event_id:(nrow(segment_dwnzd_yelt_5)+start_event_id-1)-1
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_5$YEAR <- rep.int(x=1:catfile_target_size, times=as.numeric(table(segment_dwnzd_yelt_5$YEAR)))
      
      # [convergence study, unofficial seed disabled] segment_nonnull_lobs_5 <- colnames(segment_dwnzd_yelt_5[, ..tmp_names_5])[colSums(segment_dwnzd_yelt_5[, ..tmp_names_5])>0]
      # [convergence study, unofficial seed disabled] segment_nonnull_events_5 <- rowSums(segment_dwnzd_yelt_5[, ..tmp_names_5])>0
      
      # [convergence study, unofficial seed disabled] if (length(segment_nonnull_lobs_5)>0){
        
        # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_5 <- segment_dwnzd_yelt_5[segment_nonnull_events_5, c(..base_names, ..segment_nonnull_lobs_5)]
        
        # [convergence study, unofficial seed disabled] tmp <- paste("MM",entity_name,entity_name,peril_type,peril_type,"000000",local_currency,sep="_")
        
        # [convergence study, unofficial seed disabled] # For AoC : only save it for Central run
        # [convergence study, unofficial seed disabled] if(id_run == "Central"){
          # [convergence study, unofficial seed disabled] fwrite(segment_dwnzd_yelt_5, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_",segment,"_5",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
          # [convergence study, unofficial seed disabled] fwrite(segment_dwnzd_yelt_5, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_",segment,"_5",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
        # [convergence study, unofficial seed disabled] }
      # [convergence study, unofficial seed disabled] }
  # [convergence study, unofficial seed disabled] }

  # [convergence study, unofficial seed disabled] for (segment in catfile_segment_granularity_6){
    
      # [convergence study, unofficial seed disabled] tmp_names_6 <- Macro_Zones_simu_results_6[[z]][["YELT_segment"]][[segment]]
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_6 <- Macro_Zones_simu_results_6[[z]][["YELT_data"]][YEAR %in% year_dwnzd_6, c(..base_names, ..tmp_names_6)]
      
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_6$EVENTID <- start_event_id:(nrow(segment_dwnzd_yelt_6)+start_event_id-1)-1
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_6$YEAR <- rep.int(x=1:catfile_target_size, times=as.numeric(table(segment_dwnzd_yelt_6$YEAR)))
      
      # [convergence study, unofficial seed disabled] segment_nonnull_lobs_6 <- colnames(segment_dwnzd_yelt_6[, ..tmp_names_6])[colSums(segment_dwnzd_yelt_6[, ..tmp_names_6])>0]
      # [convergence study, unofficial seed disabled] segment_nonnull_events_6 <- rowSums(segment_dwnzd_yelt_6[, ..tmp_names_6])>0
      
      # [convergence study, unofficial seed disabled] if (length(segment_nonnull_lobs_6)>0){
        
        # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_6 <- segment_dwnzd_yelt_6[segment_nonnull_events_6, c(..base_names, ..segment_nonnull_lobs_6)]
        
        # [convergence study, unofficial seed disabled] tmp <- paste("MM",entity_name,entity_name,peril_type,peril_type,"000000",local_currency,sep="_")
        
        # [convergence study, unofficial seed disabled] # For AoC : only save it for Central run
        # [convergence study, unofficial seed disabled] if(id_run == "Central"){
          # [convergence study, unofficial seed disabled] fwrite(segment_dwnzd_yelt_6, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_",segment,"_6",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
          # [convergence study, unofficial seed disabled] fwrite(segment_dwnzd_yelt_6, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_",segment,"_6",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
        # [convergence study, unofficial seed disabled] }
      # [convergence study, unofficial seed disabled] }
  # [convergence study, unofficial seed disabled] }

  # [convergence study, unofficial seed disabled] for (segment in catfile_segment_granularity_7){
    
      # [convergence study, unofficial seed disabled] tmp_names_7 <- Macro_Zones_simu_results_7[[z]][["YELT_segment"]][[segment]]
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_7 <- Macro_Zones_simu_results_7[[z]][["YELT_data"]][YEAR %in% year_dwnzd_7, c(..base_names, ..tmp_names_7)]
      
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_7$EVENTID <- start_event_id:(nrow(segment_dwnzd_yelt_7)+start_event_id-1)-1
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_7$YEAR <- rep.int(x=1:catfile_target_size, times=as.numeric(table(segment_dwnzd_yelt_7$YEAR)))
      
      # [convergence study, unofficial seed disabled] segment_nonnull_lobs_7 <- colnames(segment_dwnzd_yelt_7[, ..tmp_names_7])[colSums(segment_dwnzd_yelt_7[, ..tmp_names_7])>0]
      # [convergence study, unofficial seed disabled] segment_nonnull_events_7 <- rowSums(segment_dwnzd_yelt_7[, ..tmp_names_7])>0
      
      # [convergence study, unofficial seed disabled] if (length(segment_nonnull_lobs_7)>0){
        
        # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_7 <- segment_dwnzd_yelt_7[segment_nonnull_events_7, c(..base_names, ..segment_nonnull_lobs_7)]
        
        # [convergence study, unofficial seed disabled] tmp <- paste("MM",entity_name,entity_name,peril_type,peril_type,"000000",local_currency,sep="_")
        
        # [convergence study, unofficial seed disabled] # For AoC : only save it for Central run
        # [convergence study, unofficial seed disabled] if(id_run == "Central"){
          # [convergence study, unofficial seed disabled] fwrite(segment_dwnzd_yelt_7, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_",segment,"_7",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
          # [convergence study, unofficial seed disabled] fwrite(segment_dwnzd_yelt_7, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_",segment,"_7",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
        # [convergence study, unofficial seed disabled] }
      # [convergence study, unofficial seed disabled] }
  # [convergence study, unofficial seed disabled] }

  # [convergence study, unofficial seed disabled] for (segment in catfile_segment_granularity_8){
    
      # [convergence study, unofficial seed disabled] tmp_names_8 <- Macro_Zones_simu_results_8[[z]][["YELT_segment"]][[segment]]
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_8 <- Macro_Zones_simu_results_8[[z]][["YELT_data"]][YEAR %in% year_dwnzd_8, c(..base_names, ..tmp_names_8)]
      
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_8$EVENTID <- start_event_id:(nrow(segment_dwnzd_yelt_8)+start_event_id-1)-1
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_8$YEAR <- rep.int(x=1:catfile_target_size, times=as.numeric(table(segment_dwnzd_yelt_8$YEAR)))
      
      # [convergence study, unofficial seed disabled] segment_nonnull_lobs_8 <- colnames(segment_dwnzd_yelt_8[, ..tmp_names_8])[colSums(segment_dwnzd_yelt_8[, ..tmp_names_8])>0]
      # [convergence study, unofficial seed disabled] segment_nonnull_events_8 <- rowSums(segment_dwnzd_yelt_8[, ..tmp_names_8])>0
      
      # [convergence study, unofficial seed disabled] if (length(segment_nonnull_lobs_8)>0){
        
        # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_8 <- segment_dwnzd_yelt_8[segment_nonnull_events_8, c(..base_names, ..segment_nonnull_lobs_8)]
        
        # [convergence study, unofficial seed disabled] tmp <- paste("MM",entity_name,entity_name,peril_type,peril_type,"000000",local_currency,sep="_")
        
        # [convergence study, unofficial seed disabled] # For AoC : only save it for Central run
        # [convergence study, unofficial seed disabled] if(id_run == "Central"){
          # [convergence study, unofficial seed disabled] fwrite(segment_dwnzd_yelt_8, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_",segment,"_8",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
          # [convergence study, unofficial seed disabled] fwrite(segment_dwnzd_yelt_8, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_",segment,"_8",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
        # [convergence study, unofficial seed disabled] }
      # [convergence study, unofficial seed disabled] }
  # [convergence study, unofficial seed disabled] }

  # [convergence study, unofficial seed disabled] for (segment in catfile_segment_granularity_9){
    
      # [convergence study, unofficial seed disabled] tmp_names_9 <- Macro_Zones_simu_results_9[[z]][["YELT_segment"]][[segment]]
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_9 <- Macro_Zones_simu_results_9[[z]][["YELT_data"]][YEAR %in% year_dwnzd_9, c(..base_names, ..tmp_names_9)]
      
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_9$EVENTID <- start_event_id:(nrow(segment_dwnzd_yelt_9)+start_event_id-1)-1
      # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_9$YEAR <- rep.int(x=1:catfile_target_size, times=as.numeric(table(segment_dwnzd_yelt_9$YEAR)))
      
      # [convergence study, unofficial seed disabled] segment_nonnull_lobs_9 <- colnames(segment_dwnzd_yelt_9[, ..tmp_names_9])[colSums(segment_dwnzd_yelt_9[, ..tmp_names_9])>0]
      # [convergence study, unofficial seed disabled] segment_nonnull_events_9 <- rowSums(segment_dwnzd_yelt_9[, ..tmp_names_9])>0
      
      # [convergence study, unofficial seed disabled] if (length(segment_nonnull_lobs_9)>0){
        
        # [convergence study, unofficial seed disabled] segment_dwnzd_yelt_9 <- segment_dwnzd_yelt_9[segment_nonnull_events_9, c(..base_names, ..segment_nonnull_lobs_9)]
        
        # [convergence study, unofficial seed disabled] tmp <- paste("MM",entity_name,entity_name,peril_type,peril_type,"000000",local_currency,sep="_")
        
        # [convergence study, unofficial seed disabled] # For AoC : only save it for Central run
        # [convergence study, unofficial seed disabled] if(id_run == "Central"){
          # [convergence study, unofficial seed disabled] fwrite(segment_dwnzd_yelt_9, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_",segment,"_9",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
          # [convergence study, unofficial seed disabled] fwrite(segment_dwnzd_yelt_9, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_",segment,"_9",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
        # [convergence study, unofficial seed disabled] }
      # [convergence study, unofficial seed disabled] }
  # [convergence study, unofficial seed disabled] }
  
  print("Writing downsized catfiles completed...")

  # For AoC : only save it for Central run
  if(id_run == "Central"){
    yearly_sim_Clymene <- yearly_sim_Clymene[YEAR %in% year_dwnzd][,c('AREA','TNT','TOTAL_LOSS','LAT','LON'):=NULL] 
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_1 <- yearly_sim_Clymene_1[YEAR %in% year_dwnzd_1][,c('AREA','TNT','TOTAL_LOSS','LAT','LON'):=NULL]
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_2 <- yearly_sim_Clymene_2[YEAR %in% year_dwnzd_2][,c('AREA','TNT','TOTAL_LOSS','LAT','LON'):=NULL]
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_3 <- yearly_sim_Clymene_3[YEAR %in% year_dwnzd_3][,c('AREA','TNT','TOTAL_LOSS','LAT','LON'):=NULL]
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_4 <- yearly_sim_Clymene_4[YEAR %in% year_dwnzd_4][,c('AREA','TNT','TOTAL_LOSS','LAT','LON'):=NULL]
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_5 <- yearly_sim_Clymene_5[YEAR %in% year_dwnzd_5][,c('AREA','TNT','TOTAL_LOSS','LAT','LON'):=NULL]
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_6 <- yearly_sim_Clymene_6[YEAR %in% year_dwnzd_6][,c('AREA','TNT','TOTAL_LOSS','LAT','LON'):=NULL]
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_7 <- yearly_sim_Clymene_7[YEAR %in% year_dwnzd_7][,c('AREA','TNT','TOTAL_LOSS','LAT','LON'):=NULL]
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_8 <- yearly_sim_Clymene_8[YEAR %in% year_dwnzd_8][,c('AREA','TNT','TOTAL_LOSS','LAT','LON'):=NULL]
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_9 <- yearly_sim_Clymene_9[YEAR %in% year_dwnzd_9][,c('AREA','TNT','TOTAL_LOSS','LAT','LON'):=NULL]
    
    yearly_sim_Clymene$EVENTID <- start_event_id:(nrow(yearly_sim_Clymene)+start_event_id-1)-1
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_1$EVENTID <- start_event_id:(nrow(yearly_sim_Clymene_1)+start_event_id-1)-1
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_2$EVENTID <- start_event_id:(nrow(yearly_sim_Clymene_2)+start_event_id-1)-1
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_3$EVENTID <- start_event_id:(nrow(yearly_sim_Clymene_3)+start_event_id-1)-1
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_4$EVENTID <- start_event_id:(nrow(yearly_sim_Clymene_4)+start_event_id-1)-1
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_5$EVENTID <- start_event_id:(nrow(yearly_sim_Clymene_5)+start_event_id-1)-1
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_6$EVENTID <- start_event_id:(nrow(yearly_sim_Clymene_6)+start_event_id-1)-1
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_7$EVENTID <- start_event_id:(nrow(yearly_sim_Clymene_7)+start_event_id-1)-1
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_8$EVENTID <- start_event_id:(nrow(yearly_sim_Clymene_8)+start_event_id-1)-1
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_9$EVENTID <- start_event_id:(nrow(yearly_sim_Clymene_9)+start_event_id-1)-1
    
    tmp_years <- factor(yearly_sim_Clymene$YEAR, levels=1:50000)
    # [convergence study, unofficial seed disabled] tmp_years_1 <- factor(yearly_sim_Clymene_1$YEAR, levels=1:50000)
    # [convergence study, unofficial seed disabled] tmp_years_2 <- factor(yearly_sim_Clymene_2$YEAR, levels=1:50000)
    # [convergence study, unofficial seed disabled] tmp_years_3 <- factor(yearly_sim_Clymene_3$YEAR, levels=1:50000)
    # [convergence study, unofficial seed disabled] tmp_years_4 <- factor(yearly_sim_Clymene_4$YEAR, levels=1:50000)
    # [convergence study, unofficial seed disabled] tmp_years_5 <- factor(yearly_sim_Clymene_5$YEAR, levels=1:50000)
    # [convergence study, unofficial seed disabled] tmp_years_6 <- factor(yearly_sim_Clymene_6$YEAR, levels=1:50000)
    # [convergence study, unofficial seed disabled] tmp_years_7 <- factor(yearly_sim_Clymene_7$YEAR, levels=1:50000)
    # [convergence study, unofficial seed disabled] tmp_years_8 <- factor(yearly_sim_Clymene_8$YEAR, levels=1:50000)
    # [convergence study, unofficial seed disabled] tmp_years_9 <- factor(yearly_sim_Clymene_9$YEAR, levels=1:50000)
    
    yearly_sim_Clymene$YEAR <- rep.int(x=1:catfile_target_size, times=as.numeric(table(yearly_sim_Clymene$YEAR)))
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_1$YEAR <- rep.int(x=1:catfile_target_size, times=as.numeric(table(yearly_sim_Clymene_1$YEAR)))
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_2$YEAR <- rep.int(x=1:catfile_target_size, times=as.numeric(table(yearly_sim_Clymene_2$YEAR)))
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_3$YEAR <- rep.int(x=1:catfile_target_size, times=as.numeric(table(yearly_sim_Clymene_3$YEAR)))
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_4$YEAR <- rep.int(x=1:catfile_target_size, times=as.numeric(table(yearly_sim_Clymene_4$YEAR)))
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_5$YEAR <- rep.int(x=1:catfile_target_size, times=as.numeric(table(yearly_sim_Clymene_5$YEAR)))
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_6$YEAR <- rep.int(x=1:catfile_target_size, times=as.numeric(table(yearly_sim_Clymene_6$YEAR)))
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_7$YEAR <- rep.int(x=1:catfile_target_size, times=as.numeric(table(yearly_sim_Clymene_7$YEAR)))
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_8$YEAR <- rep.int(x=1:catfile_target_size, times=as.numeric(table(yearly_sim_Clymene_8$YEAR)))
    # [convergence study, unofficial seed disabled] yearly_sim_Clymene_9$YEAR <- rep.int(x=1:catfile_target_size, times=as.numeric(table(yearly_sim_Clymene_9$YEAR)))
    
    final_pool_catfile <- from_ManMade_to_pool_catfile(mapping_clymene_catfile, yearly_sim_Clymene)
    # [convergence study, unofficial seed disabled] final_pool_catfile_1 <- from_ManMade_to_pool_catfile(mapping_clymene_catfile, yearly_sim_Clymene_1)
    # [convergence study, unofficial seed disabled] final_pool_catfile_2 <- from_ManMade_to_pool_catfile(mapping_clymene_catfile, yearly_sim_Clymene_2)
    # [convergence study, unofficial seed disabled] final_pool_catfile_3 <- from_ManMade_to_pool_catfile(mapping_clymene_catfile, yearly_sim_Clymene_3)
    # [convergence study, unofficial seed disabled] final_pool_catfile_4 <- from_ManMade_to_pool_catfile(mapping_clymene_catfile, yearly_sim_Clymene_4)
    # [convergence study, unofficial seed disabled] final_pool_catfile_5 <- from_ManMade_to_pool_catfile(mapping_clymene_catfile, yearly_sim_Clymene_5)
    # [convergence study, unofficial seed disabled] final_pool_catfile_6 <- from_ManMade_to_pool_catfile(mapping_clymene_catfile, yearly_sim_Clymene_6)
    # [convergence study, unofficial seed disabled] final_pool_catfile_7 <- from_ManMade_to_pool_catfile(mapping_clymene_catfile, yearly_sim_Clymene_7)
    # [convergence study, unofficial seed disabled] final_pool_catfile_8 <- from_ManMade_to_pool_catfile(mapping_clymene_catfile, yearly_sim_Clymene_8)
    # [convergence study, unofficial seed disabled] final_pool_catfile_9 <- from_ManMade_to_pool_catfile(mapping_clymene_catfile, yearly_sim_Clymene_9)
    
    fwrite(final_pool_catfile, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_","pool_property",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
    fwrite(final_pool_catfile, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_","pool_property",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(final_pool_catfile_1, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_","pool_property_1",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(final_pool_catfile_1, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_","pool_property_1",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(final_pool_catfile_2, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_","pool_property_2",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(final_pool_catfile_2, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_","pool_property_2",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(final_pool_catfile_3, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_","pool_property_3",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(final_pool_catfile_3, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_","pool_property_3",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(final_pool_catfile_4, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_","pool_property_4",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(final_pool_catfile_4, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_","pool_property_4",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(final_pool_catfile_5, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_","pool_property_5",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(final_pool_catfile_5, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_","pool_property_5",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(final_pool_catfile_6, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_","pool_property_6",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(final_pool_catfile_6, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_","pool_property_6",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(final_pool_catfile_7, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_","pool_property_7",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(final_pool_catfile_7, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_","pool_property_7",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(final_pool_catfile_8, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_","pool_property_8",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(final_pool_catfile_8, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_","pool_property_8",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(final_pool_catfile_9, file=paste(path_dwzd_tmp,"/","f1_",tmp,"_","pool_property_9",".csv",sep=""),sep=";",dec=",",row.names=FALSE,quote=FALSE)
    # [convergence study, unofficial seed disabled] fwrite(final_pool_catfile_9, file=paste(path_dwzd_tmp,"/","f2_",tmp,"_","pool_property_9",".csv",sep=""),sep=",",dec=".",row.names=FALSE,quote=FALSE)
  }

  print(paste("Downsizing completed for ",z,sep=""))
  
}

# [convergence study, unofficial seed disabled] rm(segment_yelt, segment_yelt_1, segment_yelt_2, segment_yelt_3, segment_yelt_4, segment_yelt_5, segment_yelt_6, segment_yelt_7, segment_yelt_8, segment_yelt_9,
   # [convergence study, unofficial seed disabled] zone_yelt, zone_yelt_1, zone_yelt_2, zone_yelt_3, zone_yelt_4, zone_yelt_5, zone_yelt_6, zone_yelt_7, zone_yelt_8, zone_yelt_9,
   # [convergence study, unofficial seed disabled] yearly_sto, yearly_sto_1, yearly_sto_2, yearly_sto_3, yearly_sto_4, yearly_sto_5, yearly_sto_6, yearly_sto_7, yearly_sto_8, yearly_sto_9,
   # [convergence study, unofficial seed disabled] yearly_sto_dwnzd, yearly_sto_dwnzd_1, yearly_sto_dwnzd_2, yearly_sto_dwnzd_3, yearly_sto_dwnzd_4, yearly_sto_dwnzd_5, yearly_sto_dwnzd_6, yearly_sto_dwnzd_7, yearly_sto_dwnzd_8, yearly_sto_dwnzd_9,
   # [convergence study, unofficial seed disabled] segment_dwnzd_yelt,
   # [convergence study, unofficial seed disabled] yearly_sim_Clymene, yearly_sim_Clymene_1, yearly_sim_Clymene_2, yearly_sim_Clymene_3, yearly_sim_Clymene_4, yearly_sim_Clymene_5, yearly_sim_Clymene_6, yearly_sim_Clymene_7, yearly_sim_Clymene_8, yearly_sim_Clymene_9,
   # [convergence study, unofficial seed disabled] yearly_sim_Clymene_list, yearly_sim_Clymene_list_1, yearly_sim_Clymene_list_2, yearly_sim_Clymene_list_3, yearly_sim_Clymene_list_4, yearly_sim_Clymene_list_5, yearly_sim_Clymene_list_6, yearly_sim_Clymene_list_7, yearly_sim_Clymene_list_8, yearly_sim_Clymene_list_9,
   # [convergence study, unofficial seed disabled] final_pool_catfile, final_pool_catfile_1, final_pool_catfile_2, final_pool_catfile_3, final_pool_catfile_4, final_pool_catfile_5, final_pool_catfile_6, final_pool_catfile_7, final_pool_catfile_8, final_pool_catfile_9,
   # [convergence study, unofficial seed disabled] lob_names, lob_names_1, lob_names_2, lob_names_3, lob_names_4, lob_names_5, lob_names_6, lob_names_7, lob_names_8, lob_names_9,
   # [convergence study, unofficial seed disabled] year_dwnzd, year_dwnzd_1, year_dwnzd_2, year_dwnzd_3, year_dwnzd_4, year_dwnzd_5, year_dwnzd_6, year_dwnzd_7, year_dwnzd_8, year_dwnzd_9,
   # [convergence study, unofficial seed disabled] tmp_lob_names_seg, tmp_lob_names_seg_1, tmp_lob_names_seg_2, tmp_lob_names_seg_3, tmp_lob_names_seg_4, tmp_lob_names_seg_5, tmp_lob_names_seg_6, tmp_lob_names_seg_7, tmp_lob_names_seg_8, tmp_lob_names_seg_9,
   # [convergence study, unofficial seed disabled] unique_tmp_lob_names_seg, unique_tmp_lob_names_seg_1, unique_tmp_lob_names_seg_2, unique_tmp_lob_names_seg_3, unique_tmp_lob_names_seg_4, unique_tmp_lob_names_seg_5, unique_tmp_lob_names_seg_6, unique_tmp_lob_names_seg_7, unique_tmp_lob_names_seg_8, unique_tmp_lob_names_seg_9,
   # [convergence study, unofficial seed disabled] tmp_catfile_segment, tmp_catfile_segment_1, tmp_catfile_segment_2, tmp_catfile_segment_3, tmp_catfile_segment_4, tmp_catfile_segment_5, tmp_catfile_segment_6, tmp_catfile_segment_7, tmp_catfile_segment_8, tmp_catfile_segment_9,
   # [convergence study, unofficial seed disabled] tmp_years, tmp_years_1, tmp_years_2, tmp_years_3, tmp_years_4, tmp_years_5, tmp_years_6, tmp_years_7, tmp_years_8, tmp_years_9)
rm(segment_yelt, zone_yelt, yearly_sto, yearly_sto_dwnzd, segment_dwnzd_yelt, yearly_sim_Clymene, yearly_sim_Clymene_list, final_pool_catfile, lob_names, year_dwnzd, tmp_lob_names_seg, unique_tmp_lob_names_seg, tmp_catfile_segment, tmp_years)
gc()
flush.console()

# For AOC : saving inputs parameters
if(id_run == "1.1"){
  Input_parameters_1.1<-as.data.frame(Input_parameters_1.1)
  tmp_Input_parameters <- Input_parameters_1.1
}
if(id_run == "1.2"){
  Input_parameters_1.2<-as.data.frame(Input_parameters_1.2)
  tmp_Input_parameters <- Input_parameters_1.2
}
if(id_run == "1.3"){
  Input_parameters_1.3<-as.data.frame(Input_parameters_1.3)
  tmp_Input_parameters <- Input_parameters_1.3
}
if(id_run == "1.4"){
  Input_parameters_1.4<-as.data.frame(Input_parameters_1.4)
  tmp_Input_parameters <- Input_parameters_1.4
}
if(id_run == "2"){
  Input_parameters_2<-as.data.frame(Input_parameters_2)
  tmp_Input_parameters <- Input_parameters_2
}
if(id_run == "3"){
  Input_parameters_3<-as.data.frame(Input_parameters_3)
  tmp_Input_parameters <- Input_parameters_3
}
if(id_run == "4"){
  Input_parameters_4<-as.data.frame(Input_parameters_4)
  tmp_Input_parameters <- Input_parameters_4
}
if(id_run == "5"){
  Input_parameters_5<-as.data.frame(Input_parameters_5)
  tmp_Input_parameters <- Input_parameters_5
}
if(id_run == "6"){
  Input_parameters_6<-as.data.frame(Input_parameters_6)
  tmp_Input_parameters <- Input_parameters_6
}
if(id_run == "7"){
  Input_parameters_7<-as.data.frame(Input_parameters_7)
  tmp_Input_parameters <- Input_parameters_7
}
if(id_run == "Central"){
  Input_parameters<-as.data.frame(Input_parameters)
  write.table(Input_parameters,file=paste(global_output,"/Input_parameters.csv",sep=""),col.names=TRUE, row.names=FALSE,sep=",",dec=".")
  tmp_Input_parameters <- Input_parameters
}

# save.image(file="Post_YELT_downsizing_run.RData")
print("YELT downsizing step completed.")

## MJ: for AoC per LoB, update of the size of results_aoc

if(AOC == "Yes" & (id_run == "1.1")){
  
  new_lob <- unique(c(unique(mapping_clymene_catfile$lobstec), unique(new_mapping$LobSTEC), unique(old_mapping$LobSTEC)))
  
  results_aoc_lob <- data.frame(matrix(ncol = 14, nrow = 9*length(new_lob)))
  colnames(results_aoc_lob) <- c("STEC_LoB","step0", "step0bis", "step1.1", "step1.2", "step1.3", "step1.4", "step2", "step3", "step4", "step5", "step6", "step7", "step8")
  results_aoc_lob[,1] <- rep(new_lob, each = 9)
  
  names_row <- c()
  
  for (lob in new_lob){
    vect <- paste0(lob,c("_mean_prop", "_mean_supp", "_mean_tot", "_VaR_prop", "_VaR_supp", "_VaR_tot", "_STEC_prop", "_STEC_supp", "_STEC_tot")) 
    names_row <- c(names_row, vect)
  }
  
  rownames(results_aoc_lob) <- names_row
  
  results_aoc$STEC_LoB <- c(rep("All", times = 9))
  
  results_template_lob     <<- list.files(path=AOC_folder, pattern="Results_template", full.names=TRUE)
  old_RP_list              <<- read.xlsx(xlsxFile = results_template_lob, sheet = "Detail_per_lobs", cols = c(1), colNames = TRUE)
  tab_length               <<- which(old_RP_list[[1]] == "OEP at [lob x segment level]")
  old_RP_list              <<- read.xlsx(xlsxFile = results_template_lob, sheet = "Detail_per_lobs", rows = 2:tab_length, cols = c(1), colNames = TRUE)
  RP_200_row               <<- which(old_RP_list[[1]] == 200)
  tmp_aoc_results_lob      <<- read.xlsx(xlsxFile = results_template_lob, sheet = "Detail_per_lobs", rows = c(2,3,RP_200_row+2), cols = seq(from = 2, to = 2+length(new_lob)-1), colNames = TRUE) #N-1 results per LoB
  
  for (lob in unique(old_mapping$LobSTEC)){# filling of step0 results in results_aoc_lob
    
    col_name_lob <- grep(paste0("_",lob), colnames(tmp_aoc_results_lob), value = TRUE, ignore.case = TRUE)
    indices      <- which(results_aoc_lob$STEC_LoB == lob)
    
    mean_lob_step0 <- as.double(tmp_aoc_results_lob[1,col_name_lob])
    var_lob_step0  <- as.double(tmp_aoc_results_lob[2,col_name_lob])
    stec_lob_step0 <- var_lob_step0 - mean_lob_step0
    
    if (Run_supplementation == "TRUE" && (length(grep(paste0("_",lob,"$"), Pure_property_LoBS, value = TRUE, ignore.case = TRUE))>0)){ #Pure Property part
      
      results_aoc_lob[indices, "step0"] <- c(mean_lob_step0,0,mean_lob_step0,var_lob_step0,0,var_lob_step0,stec_lob_step0,0,stec_lob_step0)
      
    }else if(Run_supplementation == "TRUE" && (length(grep(paste0("_",lob,"$"), supplementation_lobs, value = TRUE, ignore.case = TRUE))>0)){ #Supplementation part
      
      results_aoc_lob[indices, "step0"] <- c(0,mean_lob_step0,mean_lob_step0,0,var_lob_step0,var_lob_step0,0,stec_lob_step0,stec_lob_step0)
      
    }else{ #No run supplementation
      results_aoc_lob[indices, "step0"] <- c(mean_lob_step0,0,mean_lob_step0,var_lob_step0,0,var_lob_step0,stec_lob_step0,0,stec_lob_step0)
      
    }
  }
  
  results_aoc <- rbind(results_aoc, results_aoc_lob)
  results_aoc$step0[which(is.na(results_aoc$step0))] <- 0
}


for(run in 1:length(Macro_Zones_simu_results)){
  
  print(paste("Starting Excel reporting step",run,sep=" ","..."))
  
  wb<-createWorkbook()
  
  yearly_complete <-Macro_Zones_simu_results_reporting[[run]]
  print(length(unique(yearly_complete$YEAR)))
  
  # For AOC : change in the inputs name depending on the id_run
  addWorksheet(wb, "Input_parameters")
  writeData(wb,sheet = "Input_parameters",x=tmp_Input_parameters,headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding",name="Input_parameters")
  
  #AEP/OEP computation for reporting
  
  # For the complete part
  table <- yearly_complete
  n_year<-length(unique(table$YEAR))
  yearly_sto<-table[,.(Gross_AEP=sum(TOTAL_LOSS),Gross_OEP=max(TOTAL_LOSS)),keyby=.(YEAR)]
  yearly_sto_AEP<-setorder(yearly_sto,"Gross_AEP")
  l_tmp<-order(yearly_sto_AEP$Gross_AEP)[ceiling(n_year*(1-1/RP))]
  tmp_AEP<-cbind(RP,Gross_AEP=yearly_sto_AEP[l_tmp,Gross_AEP])
  yearly_sto_OEP<-setorder(yearly_sto,"Gross_OEP")
  l_tmp<-order(yearly_sto_OEP$Gross_OEP)[ceiling(n_year*(1-1/RP))]
  tmp_OEP<-cbind(RP,Gross_OEP=yearly_sto_OEP[l_tmp,Gross_OEP])
  
  summary_complete_table <-list(table_AEP=data.table(tmp_AEP),table_OEP=data.table(tmp_OEP),mean=mean(yearly_sto$Gross_AEP),sd=sd(yearly_sto$Gross_AEP),non_zero_freq=sum(yearly_sto$Gross_AEP>0)/n_year)
  
  if(Run_supplementation){
    # For the pure Property part
    table <- yearly_complete
    n_year<-length(unique(table$YEAR))
    years <- table$YEAR
    tmp_cols=Pure_property_LoBS
    table <- table[,..tmp_cols] 
    table[,TOTAL_LOSS:=apply(table,1,sum)]
    table[,YEAR:=years]
    
    yearly_sto<-table[,.(Gross_AEP=sum(TOTAL_LOSS),Gross_OEP=max(TOTAL_LOSS)),keyby=.(YEAR)]
    yearly_sto_AEP<-setorder(yearly_sto,"Gross_AEP")
    l_tmp<-order(yearly_sto_AEP$Gross_AEP)[ceiling(n_year*(1-1/RP))]
    tmp_AEP<-cbind(RP,Gross_AEP=yearly_sto_AEP[l_tmp,Gross_AEP])
    
    yearly_sto_OEP<-setorder(yearly_sto,"Gross_OEP")
    l_tmp<-order(yearly_sto_OEP$Gross_OEP)[ceiling(n_year*(1-1/RP))]
    tmp_OEP<-cbind(RP,Gross_OEP=yearly_sto_OEP[l_tmp,Gross_OEP])
    
    summary_property_table <-list(table_AEP=data.table(tmp_AEP),table_OEP=data.table(tmp_OEP),mean=mean(yearly_sto$Gross_AEP),sd=sd(yearly_sto$Gross_AEP),non_zero_freq=sum(yearly_sto$Gross_AEP>0)/n_year)
    
    # For the supplementation part
    table <- yearly_complete
    n_year<-length(unique(table$YEAR))
    years <- table$YEAR
    tmp_cols=supplementation_lobs
    table <- table[,..tmp_cols] 
    table[,TOTAL_LOSS:=apply(table,1,sum)]
    table[,YEAR:=years]
    
    yearly_sto<-table[,.(Gross_AEP=sum(TOTAL_LOSS),Gross_OEP=max(TOTAL_LOSS)),keyby=.(YEAR)]
    yearly_sto_AEP<-setorder(yearly_sto,"Gross_AEP")
    l_tmp<-order(yearly_sto_AEP$Gross_AEP)[ceiling(n_year*(1-1/RP))]
    tmp_AEP<-cbind(RP,Gross_AEP=yearly_sto_AEP[l_tmp,Gross_AEP])
    
    yearly_sto_OEP<-setorder(yearly_sto,"Gross_OEP")
    l_tmp<-order(yearly_sto_OEP$Gross_OEP)[ceiling(n_year*(1-1/RP))]
    tmp_OEP<-cbind(RP,Gross_OEP=yearly_sto_OEP[l_tmp,Gross_OEP])
    
    summary_supplement_table <-list(table_AEP=data.table(tmp_AEP),table_OEP=data.table(tmp_OEP),mean=mean(yearly_sto$Gross_AEP),sd=sd(yearly_sto$Gross_AEP),non_zero_freq=sum(yearly_sto$Gross_AEP>0)/n_year)
    
  }else{
    
    summary_property_table <-  summary_complete_table 
    tmp_AEP[,2]<- 0
    tmp_OEP[,2] <- 0
    summary_supplement_table <-list(table_AEP=data.table(tmp_AEP),table_OEP=data.table(tmp_OEP),mean=0,sd=0,non_zero_freq=0)
    
  }
  
  
  # consolidate the tabs
  # exception to be handled for calibration w.o. supplementation
  
  table_AEP <- data.frame(summary_complete_table$table_AEP[,1],summary_property_table$table_AEP[,2],summary_supplement_table$table_AEP[,2],summary_complete_table$table_AEP[,2])
  colnames(table_AEP) <- c("RP","AEP property", "AEP supplement", "AEP complete")
  
  table_OEP <- data.frame(summary_complete_table$table_OEP[,1],summary_property_table$table_OEP[,2],summary_supplement_table$table_OEP[,2],summary_complete_table$table_OEP[,2])
  colnames(table_OEP) <- c("RP","OEP property", "OEP supplement", "OEP complete")
  
  table_summary <- data.frame(matrix(0,ncol=3,nrow=5))
  colnames(table_summary) <- c("property","supplement", "complete")
  rownames(table_summary) <- c("mean AEP","sd AEP","non zero year frequency","AEP 200", "STEC")
  
  ## MJ : for AoC per LoB
  if(AOC == "Yes"){
    table_summary_lob           <- data.frame(matrix(0,ncol=4,nrow=5+(3*length(new_lob))))
    colnames(table_summary_lob) <- c("property","supplement", "complete","STEC_LoB")
    names_row                   <- c("mean AEP","sd AEP","non zero year frequency","AEP 200", "STEC")
    
    for (lob in new_lob){
      vect <- paste0(lob,c("_mean_AEP","_AEP_200", "_STEC")) 
      names_row <- c(names_row, vect)
    }
    
    rownames(table_summary_lob) <- names_row
  }
  
  table_summary[1,] <- c(summary_property_table$mean,summary_supplement_table$mean,summary_complete_table$mean)
  table_summary[2,] <- c(summary_property_table$sd,summary_supplement_table$sd,summary_complete_table$sd)
  table_summary[3,] <- c(summary_property_table$non_zero_freq,summary_supplement_table$non_zero_freq,summary_complete_table$non_zero_freq)
  table_summary[4,] <- c(summary_property_table$table_AEP[RP==200]$Gross_AEP,summary_supplement_table$table_AEP[RP==200]$Gross_AEP,summary_complete_table$table_AEP[RP==200]$Gross_AEP)
  table_summary[5,] <- table_summary[4,]-table_summary[1,]
  
  ## MJ : for AoC per LoB
  if(AOC == "Yes"){
    table_summary_lob[1,] <- c(summary_property_table$mean,summary_supplement_table$mean,summary_complete_table$mean,0)
    table_summary_lob[2,] <- c(summary_property_table$sd,summary_supplement_table$sd,summary_complete_table$sd,0)
    table_summary_lob[3,] <- c(summary_property_table$non_zero_freq,summary_supplement_table$non_zero_freq,summary_complete_table$non_zero_freq,0)
    table_summary_lob[4,] <- c(summary_property_table$table_AEP[RP==200]$Gross_AEP,summary_supplement_table$table_AEP[RP==200]$Gross_AEP,summary_complete_table$table_AEP[RP==200]$Gross_AEP,0)
    table_summary_lob[5,] <- table_summary_lob[4,]-table_summary_lob[1,]
    table_summary_lob[1:5,4] <- rep("All", times = 5)
    table_summary_lob[6:nrow(table_summary_lob),4] <- rep(new_lob, each = 3)
    
    for (lob in new_lob){
      nyear     <- length(unique(yearly_complete$YEAR))
      table_lob <- yearly_complete
      
      col_name_lob <- grep(paste0("_",lob,"$"), colnames(table_lob), value = TRUE, ignore.case = TRUE)
      
      if (length(col_name_lob) == 0){
        
        indices                                  <- which(table_summary_lob$STEC_LoB == lob)
        table_summary_lob[indices, "complete"]   <- c(0,0,0)
        table_summary_lob[indices, "supplement"] <- c(0,0,0)
        table_summary_lob[indices, "property"]   <- c(0,0,0)
        
      }else{
        
        table_lob                              <- table_lob[,.(sum_lob = sum(get(col_name_lob))),keyby=.(YEAR)]
        mean_lob                               <- mean(table_lob$sum_lob)
        var_lob                                <- sort(table_lob$sum_lob)[ceiling(n_year*(1-1/200))]
        steclob                                <- var_lob - mean_lob
        indices                                <- which(table_summary_lob$STEC_LoB == lob)
        table_summary_lob[indices, "complete"] <- c(mean_lob, var_lob, steclob)
        
        
        if (Run_supplementation == "TRUE" && (col_name_lob %in% Pure_property_LoBS)){ #Pure property part
          
          table_summary_lob[indices, "property"]   <- c(mean_lob, var_lob, steclob)
          table_summary_lob[indices, "supplement"] <- c(0,0,0)
          
        }else if(Run_supplementation == "TRUE" && (col_name_lob %in% supplementation_lobs)){ #Supplementation part
          
          table_summary_lob[indices, "supplement"] <- c(mean_lob, var_lob, steclob)
          table_summary_lob[indices, "property"]   <- c(0,0,0)
          
        }else{ #No run supplementation
          table_summary_lob[indices, "property"]   <- c(mean_lob, var_lob, steclob)
          table_summary_lob[indices, "supplement"] <- c(0,0,0)
        }
      }
    }
  }
  
  # For AOC - completion of AoC results
  if(AOC == "Yes"){
    #results_aoc[col_aoc]   <- c(table_summary[1,1],table_summary[1,2],table_summary[1,3], table_summary[4,1],table_summary[4,2],table_summary[4,3], table_summary[5,1],table_summary[5,2],table_summary[5,3])
    results_aoc[col_aoc+1] <- c(c(table_summary_lob[1,1],table_summary_lob[1,2],table_summary_lob[1,3], table_summary_lob[4,1],table_summary_lob[4,2],table_summary_lob[4,3], table_summary_lob[5,1],table_summary_lob[5,2],table_summary_lob[5,3]), as.vector(t(table_summary_lob[6:nrow(table_summary_lob), 1:3])))
    results_aoc            <<- results_aoc
    results_aoc$step0bis   <- "To be completed manually"
  }
  
  addWorksheet(wb, paste("Summary_RunID_",run,sep = ""))
  writeData(wb,sheet = paste("Summary_RunID_",run,sep = ""),x=table_AEP,colNames = TRUE,headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding")
  writeData(wb,sheet = paste("Summary_RunID_",run,sep = ""),x=table_OEP,colNames = TRUE,headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding",startCol = ncol(table_summary)+2)
  writeData(wb,sheet = paste("Summary_RunID_",run,sep = ""),x=table_summary,startCol = 2*ncol(table_summary)+4,rowNames = TRUE,colNames = TRUE,headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding")
  
  # Hazard for reporting
  addWorksheet(wb, "Hazard")
  
  #freq
  if(length(names(area_program[[1]]))==1){
    report_freq <- freqs[[1]]
    names(report_freq) <- c("frequency","variance")
    writeData(wb,sheet = "Hazard",x=data.frame(freqs),colNames = TRUE,rowNames = TRUE,headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding")  
  }else{
    report_freq <- do.call(rbind,freq)
    rownames(report_freq) <- names(freq)
    report_freq <- report_freq[rownames(report_freq)%in%names(area_program[[1]]),]
    
    colnames(report_freq) <- c("frequency","variance")
    
    writeData(wb,sheet = "Hazard",x=report_freq,headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding",rowNames = TRUE) 
  }
  
  #sev
  
  start_row <- 1
  tmp_sev <- sev
  for(i in 1:length(sev)){
    tmp_sev <- sev[[i]]
    rownames(tmp_sev) <- paste(names(sev)[i],rownames(tmp_sev),sep = "_")
    writeData(wb,sheet = "Hazard",rowNames = TRUE,x=tmp_sev,startCol = 6,startRow = start_row,headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding") 
    start_row <- start_row+3
    
  }
  
  # write sheet
  table_area_allocation<-t(as.data.frame(area_allocation[run,]))
  colnames(table_area_allocation)<- colnames(area_allocation)
  tmp_col_area<-colnames(table_area_allocation)[table_area_allocation[1,]>0]
  table_area_allocation=as.data.frame(t(data.frame(table_area_allocation[,table_area_allocation[1,]>0])))
  rownames(table_area_allocation) <- paste("Theoretical Area allocation - ","Run_ID",run)
  colnames(table_area_allocation) <- tmp_col_area
  table_area_allocation <- table_area_allocation[,order(colnames(table_area_allocation))]
  writeData(wb,sheet = "Hazard",x=table_area_allocation,startRow = 4+max(nrow(report_freq),3*length(sev)),headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding",rowNames = TRUE)
  
  #empirical repartition of cities
  table_empirical_allocation <- as.data.frame(table(yearly_complete$AREA[yearly_complete$AREA!="No_Attacks"]))
  colnames(table_empirical_allocation)[1] <- "sub_zone"
  tmp_allocation<-list.files(path=geog_area,pattern="YELT_areas_allocation.csv",full.names=TRUE)
  tmp_allocation<-read.csv(tmp_allocation,stringsAsFactors=FALSE,header=FALSE)
  
  tmp_data=as.data.frame(t(tmp_allocation))
  tmp_data=tmp_data[-1,-c(3,4)]
  colnames(tmp_data)=c("Macro_zone","sub_zone")
  table_empirical_allocation <- as.data.table(merge(table_empirical_allocation,tmp_data))
  table_empirical_allocation[,tot_zone:=sum(Freq),by=list(Macro_zone)]
  table_empirical_allocation[,percentage:=Freq/tot_zone,by=list(Macro_zone)]
  table_reporting <- as.data.frame(t(as.data.frame(table_empirical_allocation$percentage)))
  colnames(table_reporting) <- table_empirical_allocation$sub_zone
  rownames(table_reporting) <- paste("Empirical Area allocation - ","Run_ID",run)
  table_reporting<-table_reporting[,order(colnames(table_reporting))]
  writeData(wb,sheet = "Hazard",x=table_reporting,startRow = 6+max(nrow(report_freq),3*length(sev)),headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding",rowNames = TRUE)
  
  #OEP AEP per lob
  addWorksheet(wb, "Detail_per_lobs")
  
  tmp_table <- yearly_complete
  n_year<-length(unique(tmp_table$YEAR))
  tmp_cols=setdiff(colnames(yearly_complete),c("LAT","LON","TNT","EVENTID","YEAR","AREA","TOTAL_LOSS","PROFILE"))
  tmp_reporting_lob <- AEP_OEP_per_lob(tmp_table, tmp_cols, n_year)
  
  writeData(wb,sheet = "Detail_per_lobs",x="AEP at [lob x segment level]",startCol =1, startRow = 1 )   
  writeData(wb,sheet = "Detail_per_lobs",x=tmp_reporting_lob$summary_property_table_bis_AEP,headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding",startRow=2)  
  writeData(wb,sheet = "Detail_per_lobs",x="OEP at [lob x segment level]",startCol =1, startRow = nrow(tmp_reporting_lob$summary_property_table_bis_AEP)+4)   
  writeData(wb,sheet = "Detail_per_lobs",x=tmp_reporting_lob$summary_property_table_bis_OEP,startRow = nrow(tmp_reporting_lob$summary_property_table_bis_AEP)+5,headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding")  
  
  #If two segments with same lobs names, AEP and OEP reporting for these lobs with aggregated view (sum over both segments)
  
  if(length(catfile_segment_granularity)>0){
    
    tmp_lob_names <- setdiff(colnames(yearly_complete),c("EVENTID","YEAR","TOTAL_LOSS","LON","LAT","TNT","AREA"))
    unique_tmp_lob_names <- unique(unlist(lapply(strsplit(tmp_lob_names,split="_"),function(l){l[2]})))
    
    tmp_reporting_lob_segment <- AEP_OEP_per_lob_segment(yearly_complete,unique_tmp_lob_names = unique_tmp_lob_names,n_year =length(unique(yearly_complete$YEAR)))
    
    writeData(wb,sheet = "Detail_per_lobs",x="AEP at lob level",startCol =1, startRow =nrow(tmp_reporting_lob$summary_property_table_bis_AEP)+nrow(tmp_reporting_lob$summary_property_table_bis_OEP)+7 )   
    writeData(wb,sheet = "Detail_per_lobs",x=tmp_reporting_lob_segment$summary_property_table_bis_AEP,headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding",startRow=nrow(tmp_reporting_lob$summary_property_table_bis_AEP)+nrow(tmp_reporting_lob$summary_property_table_bis_OEP)+8)
    writeData(wb,sheet = "Detail_per_lobs",x="OEP at lob level",startCol =1, startRow =2*nrow(tmp_reporting_lob$summary_property_table_bis_AEP)+nrow(tmp_reporting_lob$summary_property_table_bis_OEP)+10 )   
    writeData(wb,sheet = "Detail_per_lobs",x=tmp_reporting_lob_segment$summary_property_table_bis_OEP,startRow = 2*nrow(tmp_reporting_lob$summary_property_table_bis_AEP)+nrow(tmp_reporting_lob$summary_property_table_bis_OEP)+11,headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding")  
    
  }
  
  #Convergence study
  addWorksheet(wb, "YELT_Convergence")
  convergence_trial <- N_trials
  convergence <- NULL
  yearly_complete_convergence <- Macro_Zones_simu_results[[run]]$YELT
  for(i in 1:length(convergence_trial)){
    table <- yearly_complete_convergence[YEAR<=convergence_trial[i]]
    n_year<-length(unique(table$YEAR))
    yearly_sto<-table[,.(Gross_AEP=sum(TOTAL_LOSS),Gross_OEP=max(TOTAL_LOSS)),keyby=.(YEAR)]
    yearly_sto_AEP<-setorder(yearly_sto,"Gross_AEP")
    l_tmp<-order(yearly_sto_AEP$Gross_AEP)[ceiling(n_year*(1-1/RP))]
    tmp<-cbind(RP,Gross_AEP=yearly_sto_AEP[l_tmp,Gross_AEP])
    convergence <- rbind(convergence,c(mean(yearly_sto_AEP$Gross_AEP),tmp[RP==200,2]))
  }
  
  convergence <- cbind(convergence_trial,convergence,convergence[,2]-convergence[,1])
  colnames(convergence) <- c("N_simu","mean","AEP 200","STEC")
  writeData(wb,sheet = "YELT_Convergence",x=convergence,headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding")  
  
  if(Run_supplementation){
    #correlation check
    addWorksheet(wb, "Multiline_detail")
    
    writeData(wb,sheet = "Multiline_detail",x=c("Theoretical severity correlation matrix"),headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding")
    writeData(wb,sheet = "Multiline_detail",x=correl_matrix_tot,headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding",startRow=2)
    writeData(wb,sheet = "Multiline_detail",x=c("Empirical severity correlation matrix"),headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding",startRow=nrow(correl_matrix_tot)+3)
    writeData(wb,sheet = "Multiline_detail",x=empirical_correlation_matrix[[names(Macro_Zones_simu_results)[run]]],headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding",name = "Empirical_correlation_matrix",startRow = nrow(correl_matrix_tot)+4)
    
    writeData(wb,sheet = "Multiline_detail",x=c("Theoretical miss factors correlation matrix"),headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding",startRow=2*nrow(correl_matrix_tot)+5)
    writeData(wb,sheet = "Multiline_detail",x=correl_matrix_mf,headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding",startRow=2*nrow(correl_matrix_tot)+6)
    writeData(wb,sheet = "Multiline_detail",x=c("Empirical miss factors correlation matrix"),headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding",startRow=3*nrow(correl_matrix_tot)+8)
    writeData(wb,sheet = "Multiline_detail",x=empirical_correlation_matrix_mf[[names(Macro_Zones_simu_results)[run]]],headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding",name = "Empirical_correlation_matrix_mf",startRow=3*nrow(correl_matrix_tot)+9)
    
    
    OEP_supplement<-     read.csv( file =paste(dir_target_reporting[[run]],paste(paste("Ren",I.Main$Target.year,sep=""),I.Main$Entity.name,I.Main$SubEntity,I.Main$MM_name,I.Main$Currency,I.Main$Zone,"Suppl_OEP_conv_checks",sep="_"),".csv",sep=""), row.names=NULL)
    writeData(wb,sheet = "Multiline_detail",x=c("OEP convergence"),startCol =ncol(empirical_correlation_matrix[[names(Macro_Zones_simu_results)[run]]])+3,headerStyle =  createStyle(textDecoration = "Bold"))  
    
    writeData(wb,sheet = "Multiline_detail",x=OEP_supplement,startCol =ncol(empirical_correlation_matrix[[names(Macro_Zones_simu_results)[run]]])+3,headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding",startRow = 2)  
  }
  
  addWorksheet(wb, "AEP City full size")
  addWorksheet(wb, "AEP City downsize")
  addWorksheet(wb, "AEP City&LoB fullsize") 
  addWorksheet(wb, "AEP City&LoB downsize") 
  
  
  AEP_city_lob_full_size <- AEP_per_city(Macro_Zones_simu_results[[run]]$YELT_data)
  AEP_city_lob_downsize <- AEP_per_city(Macro_Zones_simu_results_reporting[[run]])
  
  writeData(wb,sheet = "AEP City full size",x=AEP_city_lob_full_size$AEP_per_city,headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding")  
  writeData(wb,sheet = "AEP City downsize",x=AEP_city_lob_downsize$AEP_per_city,headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding")  
  writeData(wb,sheet = "AEP City&LoB fullsize",x=AEP_city_lob_full_size$AEP_per_city_lob,headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding")  
  writeData(wb,sheet = "AEP City&LoB downsize",x=AEP_city_lob_downsize$AEP_per_city_lob,headerStyle =  createStyle(textDecoration = "Bold"),borders ="surrounding")  
  
  # save wokrbook
  
  wb_file_name<-paste(paste(global_output,paste0("/YELT/YELT_",id_run,"/YELT_downsized_final/"),names(Macro_Zones_simu_results)[run],"/",sep = ""),paste("RenYY",entity_name,peril_type,local_currency,"Results_template",names(Macro_Zones_simu_results)[run],sep="_"),".xlsx",sep="")
  saveWorkbook(wb, file = wb_file_name, overwrite = TRUE)
  
  # for AoC : writting results for AoC Template
  if(id_run == "Central" & AOC == "Yes"){
    niv_aoc               <- fread(paste0(AOC_folder, "/NIV.csv"))
    niv_aoc               <- niv_aoc[,-1]
    niv_aoc$step0bis      <- as.double(niv_aoc$step0)
    results_aoc           <- rbind(results_aoc, niv_aoc)
    results_aoc           <- as.data.frame(results_aoc)
    names_row             <- paste0("All",c("_mean_prop", "_mean_supp", "_mean_tot", "_VaR_prop", "_VaR_supp", "_VaR_tot", "_STEC_prop", "_STEC_supp", "_STEC_tot"))
    
    for (lob in new_lob){
      vect      <- paste0(lob,c("_mean_prop", "_mean_supp", "_mean_tot", "_VaR_prop", "_VaR_supp", "_VaR_tot", "_STEC_prop", "_STEC_supp", "_STEC_tot")) 
      names_row <- c(names_row, vect)
    }
    
    names_row             <- c(names_row,c("NIV portfolio", "NIV maps"))
    rownames(results_aoc) <- names_row
    results_aoc           <<- results_aoc
    startrow_inputs_para  <- nrow(results_aoc) + 2
    
    wb2 <- createWorkbook()
    
    addWorksheet(wb2, "Outputs_AoC")
    writeData(wb2,sheet = "Outputs_AoC",x=results_aoc,startCol=1, startRow=1, colNames=TRUE, rowNames=TRUE)
    writeData(wb2,sheet = "Outputs_AoC",x=rep("", length(Input_parameters$PARAMETER)),startCol=2, startRow=startrow_inputs_para, colNames=FALSE, rowNames=FALSE)
    writeData(wb2,sheet = "Outputs_AoC",x=Input_parameters$PARAMETER,startCol=1, startRow=startrow_inputs_para, colNames=FALSE, rowNames=FALSE)
    writeData(wb2,sheet = "Outputs_AoC",x=Input_parameters_0$VALUE,startCol=3, startRow=startrow_inputs_para, colNames=FALSE, rowNames=FALSE)
    writeData(wb2,sheet = "Outputs_AoC",x=Input_parameters_0$VALUE,startCol=4, startRow=startrow_inputs_para, colNames=FALSE, rowNames=FALSE)
    writeData(wb2,sheet = "Outputs_AoC",x=Input_parameters_1.1$VALUE,startCol=5, startRow=startrow_inputs_para, colNames=FALSE, rowNames=FALSE)
    writeData(wb2,sheet = "Outputs_AoC",x=Input_parameters_1.2$VALUE,startCol=6, startRow=startrow_inputs_para, colNames=FALSE, rowNames=FALSE)
    writeData(wb2,sheet = "Outputs_AoC",x=Input_parameters_1.3$VALUE,startCol=7, startRow=startrow_inputs_para, colNames=FALSE, rowNames=FALSE)
    writeData(wb2,sheet = "Outputs_AoC",x=Input_parameters_1.4$VALUE,startCol=8, startRow=startrow_inputs_para, colNames=FALSE, rowNames=FALSE)
    writeData(wb2,sheet = "Outputs_AoC",x=Input_parameters_2$VALUE,startCol=9, startRow=startrow_inputs_para, colNames=FALSE, rowNames=FALSE)
    writeData(wb2,sheet = "Outputs_AoC",x=Input_parameters_3$VALUE,startCol=10, startRow=startrow_inputs_para, colNames=FALSE, rowNames=FALSE)
    writeData(wb2,sheet = "Outputs_AoC",x=Input_parameters_4$VALUE,startCol=11, startRow=startrow_inputs_para, colNames=FALSE, rowNames=FALSE)
    writeData(wb2,sheet = "Outputs_AoC",x=Input_parameters_5$VALUE,startCol=12, startRow=startrow_inputs_para, colNames=FALSE, rowNames=FALSE)
    writeData(wb2,sheet = "Outputs_AoC",x=Input_parameters_6$VALUE,startCol=13, startRow=startrow_inputs_para, colNames=FALSE, rowNames=FALSE)
    writeData(wb2,sheet = "Outputs_AoC",x=Input_parameters_7$VALUE,startCol=14, startRow=startrow_inputs_para, colNames=FALSE, rowNames=FALSE)
    writeData(wb2,sheet = "Outputs_AoC",x=Input_parameters$VALUE,startCol=15, startRow=startrow_inputs_para, colNames=FALSE, rowNames=FALSE)
    
    wb2_file_name_aoc <- paste(paste(global_output,paste0("/YELT/YELT_",id_run,"/YELT_downsized_final/"),names(Macro_Zones_simu_results)[run],"/",sep = ""),paste("RenYY",entity_name,peril_type,local_currency,"Results_AoC_raw_data",names(Macro_Zones_simu_results)[run],sep="_"),".xlsx",sep="")
    saveWorkbook(wb2, file = wb2_file_name_aoc, overwrite = TRUE)
    
    if(length(Macro_Zones_simu_results)>1){
      results_aoc <- results_aoc[rownames(results_aoc) != c("NIV portfolio", "NIV maps"),]
    }
    
    #wb3 <- loadWorkbook(paste0(app_dir,"/www/AoC/AXA GIE - Terror & Conflag - Template AoC_def.xlsx"))
    #writeData(wb3,sheet = "Outputs_AoC",x=results_aoc,startCol=3, startRow=4, colNames=FALSE, rowNames=FALSE)
    #writeData(wb3,sheet = "Outputs_AoC",x=Input_parameters$PARAMETER,startCol=2, startRow=16, colNames=FALSE, rowNames=FALSE)
    #writeData(wb3,sheet = "Outputs_AoC",x=Input_parameters_0$VALUE,startCol=3, startRow=16, colNames=FALSE, rowNames=FALSE)
    #writeData(wb3,sheet = "Outputs_AoC",x=Input_parameters_0$VALUE,startCol=4, startRow=16, colNames=FALSE, rowNames=FALSE)
    #writeData(wb3,sheet = "Outputs_AoC",x=Input_parameters_1.1$VALUE,startCol=5, startRow=16, colNames=FALSE, rowNames=FALSE)
    #writeData(wb3,sheet = "Outputs_AoC",x=Input_parameters_1.2$VALUE,startCol=6, startRow=16, colNames=FALSE, rowNames=FALSE)
    #writeData(wb3,sheet = "Outputs_AoC",x=Input_parameters_1.3$VALUE,startCol=7, startRow=16, colNames=FALSE, rowNames=FALSE)
    #writeData(wb3,sheet = "Outputs_AoC",x=Input_parameters_1.4$VALUE,startCol=8, startRow=16, colNames=FALSE, rowNames=FALSE)
    #writeData(wb3,sheet = "Outputs_AoC",x=Input_parameters_2$VALUE,startCol=9, startRow=16, colNames=FALSE, rowNames=FALSE)
    #writeData(wb3,sheet = "Outputs_AoC",x=Input_parameters_3$VALUE,startCol=10, startRow=16, colNames=FALSE, rowNames=FALSE)
    #writeData(wb3,sheet = "Outputs_AoC",x=Input_parameters_4$VALUE,startCol=11, startRow=16, colNames=FALSE, rowNames=FALSE)
    #writeData(wb3,sheet = "Outputs_AoC",x=Input_parameters_5$VALUE,startCol=12, startRow=16, colNames=FALSE, rowNames=FALSE)
    #writeData(wb3,sheet = "Outputs_AoC",x=Input_parameters_6$VALUE,startCol=13, startRow=16, colNames=FALSE, rowNames=FALSE)
    #writeData(wb3,sheet = "Outputs_AoC",x=Input_parameters_7$VALUE,startCol=14, startRow=16, colNames=FALSE, rowNames=FALSE)
    #writeData(wb3,sheet = "Outputs_AoC",x=Input_parameters$VALUE,startCol=15, startRow=16, colNames=FALSE, rowNames=FALSE)
    #wb3_file_name_aoc <- paste(paste(global_output,paste0("/YELT/YELT_",id_run,"/YELT_downsized_final/"),names(Macro_Zones_simu_results)[run],"/",sep = ""),paste("RenYY",entity_name,peril_type,local_currency,"Results_AoC_template",names(Macro_Zones_simu_results)[run],sep="_"),".xlsx",sep="")
    #saveWorkbook(wb3, file = wb3_file_name_aoc, overwrite = TRUE)
  }
}

rm(table,
   yearly_complete,
   yearly_complete_convergence,
   yearly_sto,
   yearly_sto_AEP,
   Macro_Zones_simu_results_reporting,
   yearly_sto_dwnzd,
   yearly_sto_OEP)
gc()

# For AOC - completion of AoC template
if(id_run == "Central"){
  rm(list=ls(all=TRUE))
  gc() 
  print("Cheers !!")
}
  



