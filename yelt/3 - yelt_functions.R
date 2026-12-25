print("Loading YELT functions...")

MatchPersoFunction <-function(value,vector)
{
  for (i in 1:length(vector))
  {
    if (isTRUE(all.equal(vector[i],value)))
    {
      return(i)
    }
  }
}

# monotonic cubic splin are assessed and interpolated for each loss column individually
get_spline<-function(Stoch_loss,epicenter,loss_cols,sampling){	
  res<-as.data.table(lapply(as.list(loss_cols),function(l) 
    spline(	
      x=Stoch_loss[,TNT],
      y=Stoch_loss[,.SD,.SDcols=l][[1]],
      xout=sampling,
      method="hyman")$y ))
  setnames(res,loss_cols)
  res[,c("Lat_lon","TNT_ref"):=list(epicenter,sampling)]
  return(res[,])
}

## extract sensitivity runs summary
get_sim_QT<-function(CF,percentile=0.995){
  
  CF<-CF[,.(EVENTID,YEAR,AREA,LAT,LON,TNT,TOTAL_LOSS)]
  AEP<-CF[,sum(TOTAL_LOSS),by=YEAR]
  OEP<-CF[,max(TOTAL_LOSS),by=YEAR]
  
  AEP<-AEP[order(AEP$V1),]
  OEP<-OEP[order(OEP$V1),]
  
  scen<-as.numeric(AEP[ceiling(nrow(AEP)*percentile),"YEAR"])
  res<-list(Mean=mean(AEP$V1),Scen_VaR=sum(CF[YEAR==scen,TOTAL_LOSS]),Scen_TVaR=mean(AEP[c(ceiling(nrow(AEP)*percentile):nrow(AEP)),V1]),Scen_detail=CF[YEAR==scen,])
  
  return(res)
  
}


## draw country correlated samples for frequency

get_correlated_frequency <- function(country,nb_simu,correl_matrix,freq,runID,Macro_Zone){
  
  country_names <- colnames(correl_matrix)
  correl_matrix<-as.matrix(correl_matrix)
  rownames(correl_matrix)<-country_names
  reduced_correl <- reduce_correlation_matrix(correl_matrix)
  Freq_corr_cholesky <- t(chol(reduced_correl[[1]])) 
  sample<-get_correlated_freq_sample(Freq_corr_cholesky=Freq_corr_cholesky,lob_loss=matrix(0,nrow = nb_simu,ncol = ncol(Freq_corr_cholesky),dimnames=list(NULL,colnames(Freq_corr_cholesky))))
  
  if (!is.null(dim(reduced_correl[[2]]))) {
    sample_temp <- matrix(nrow=nrow(sample),ncol=length(country_names),0)
    colnames(sample_temp) <- country_names
    sample_temp [ , match ( colnames(sample),colnames(sample_temp) )  ] <- sample
    for (k in 1:length(reduced_correl[[2]][,1])) {
      sample_temp[,   reduced_correl[[2]][k,2]   ] <- sample[, colnames(sample) == country_names[ reduced_correl[[2]][k,1] ]   ]
    }
    sample <- sample_temp
  }
  
  tmp_sample<-qnorm(sample,mean=0L,sd=1L,lower=TRUE)
  #print(round(cor(tmp_sample),3))
  
  # For AOC : only write it for Central step
  if(id_run == "Central"){
    tmp_name<-paste(paste(path_full_YELT,"/Macro_Zones/",sep=""),paste(runID,Macro_Zone,"MM_Frequency_simulated_correlation.csv",sep=" - "),sep="/")
    write.csv(round(cor(tmp_sample),3),file=tmp_name,row.names=TRUE)
  }

  return(q_freq(sample[,country],freq))
  
}

get_correlated_freq_sample<-function(Freq_corr_cholesky, lob_loss){
  variates<-matrix(rnorm(nrow(lob_loss)*ncol(lob_loss),mean=0,sd=1),nrow(lob_loss),ncol(lob_loss))
  variates<-t(Freq_corr_cholesky%*%t(variates))
  variates<-pnorm(variates,mean=0L,sd=1L,lower=TRUE)
  return(variates)
}



## inputs
## runID is a full YELT program, possibbly defined over several macro_zones (countries)
## Macro_Zone is the name of one country within a YELT program. It can contain several areas.

## zones is a sub_class with the statistical frequency repartition of each area within a macro_zone
## zones_names is a sub class with the zone names of each area within a macro_zone

get_YELT<-function(area_program,N_trials,Stoch_loss_tables,DQR_factor,Mode="YELT",seed){
  
  Macro_Zones_simu_results<-list()                                         
  tm0<-Sys.time()
  print(tm0)
  
  
  for (runID in names(area_program)){
    
    # path_final_tables <-paste0("%OutputFolder%","/tmp_YELT/","tmp_",runID)
    #    print("deuxi?me path")
    #   print(path_final_tables)
    #   dir.create(path_final_tables,showWarnings=FALSE)
    
    # this variable contains one full YELT program
    area_program_sub<-area_program[[runID]]
    Zones_simu_results<-list()
    
    # prepare the frequency correlation matrix	
    country_names <- sort(colnames(Clymene_referential$TERROR_FREQ_CORRELATION))
    if(peril_type=="TE"){
      correlation_matrix<-Clymene_referential$TERROR_FREQ_CORRELATION					
    }else{
      country_names<- c(country_names,sort(setdiff(names(area_program[[1]]),country_names)))
      correlation_matrix<-diag(rep(1,length(country_names)))
      colnames(correlation_matrix) <- country_names
      rownames(correlation_matrix) <- country_names
    }
    
    seed_country <- 1:length(country_names)
    names(seed_country) <- country_names
    
    
    for (Macro_Zone in names(area_program_sub)){
      
      # the procedure loops though all macro_zone of the runID
      
      print(paste(runID,Macro_Zone,sep=" - "))
      tm1<-Sys.time()
      
      # this is the main sub_structure of the result variable
      Zones_simu_area<-list()
      
      for(n_trial in N_trials){
        
        # Under sensitivity mode, several size of YELT can be defined to test for convergence.
        print(n_trial)
        tm2<-Sys.time()
        
        # set seed to predefined value to ensure simulation results are replicable
        set.seed(seed)
  
        n_sim<-get_correlated_frequency(country = Macro_Zone,nb_simu = n_trial,correl_matrix = correlation_matrix,freq = freqs[[Macro_Zone]],runID,Macro_Zone)
        
        # assess each area frequency based on realization of attacks frequency component
        if(seed == 0){
          set.seed(seed_country[Macro_Zone])
        }else{
          set.seed(seed+10)
        }

        sim_zones<-cut(runif(sum(n_sim)),area_program_sub[[Macro_Zone]][["zones"]],labels=area_program_sub[[Macro_Zone]][["zones_names"]],include.lowest=TRUE)
        sim_zones_ord<-order(sim_zones)
        ordered_zones<-table(sim_zones)                          
        
        start = Sys.time()
        yearly_sim<-NULL
        
        print(round(ordered_zones/sum(ordered_zones)*100,1))
        for(zone in names(ordered_zones)){
          
          sev_zone <- sev[[area_program_sub[[Macro_Zone]]$zone_sev_type[[zone]]]]
          tmp_Stoch_loss_tables <- Stoch_loss_tables[[zone]]
          if(seed == 0){
            set.seed(seed_country[Macro_Zone])
          }else{
            set.seed(seed+10)
          }
            
          TNT_q_floor<-p_sev(TNT_floor,sev_zone)                                     
          TNT_simulated<- q_sev(runif(ordered_zones[zone],min=TNT_q_floor,max=1),sev_zone)
          table_TNT_simulated <- data.table(TNT_simulated=TNT_simulated,
                                            TNT_simulated_class=cut(TNT_simulated,
                                                                    
                                                                    breaks = sort(unique(c(weight_referential$CLASSES_mapping$min,weight_referential$CLASSES_mapping$max))),
                                                                    
                                                                    labels = if(area_weights_methods[[zone]]=="entity_weights"){
                                                                      
                                                                      rep("WEIGHT",length(weight_referential$CLASSES_mapping$class))
                                                                      
                                                                    }else{
                                                                      
                                                                      weight_referential$CLASSES_mapping$class
                                                                      
                                                                    },
                                                                    
                                                                    include.lowest = T
                                                                    
                                            ))
          
          
          
          
          
          tmp_Stoch_loss_tables$Lat_lon <- paste(tmp_Stoch_loss_tables$LAT,tmp_Stoch_loss_tables$LON)
          tmp_Stoch_loss_tables <-  tmp_Stoch_loss_tables[order(tmp_Stoch_loss_tables$Lat_lon,tmp_Stoch_loss_tables$TNT),]
          setkey(tmp_Stoch_loss_tables,Lat_lon)
          
          #sampling event epicenters according to predefined weights
          tmp_positions = data.frame(matrix(vector(), 0, 5,
                                            dimnames=list(c(), c("Position", "LAT", "LON","PROFILE","TNT_SECONDARY_FLOOR"))),
                                     stringsAsFactors=F)
          
          
          for(tmp_class in unique(table_TNT_simulated$TNT_simulated_class)){
            tmp_indices <- which(table_TNT_simulated$TNT_simulated_class==tmp_class)
            
            tmp_labels<-intersect(which(!duplicated(tmp_Stoch_loss_tables[,c("LAT","LON")])),which(tmp_Stoch_loss_tables[,..tmp_class]>0))
            tmp_positions_class<-subset(tmp_Stoch_loss_tables[tmp_labels],select=c("LAT","LON",tmp_class,"TNT_SECONDARY_FLOOR"))
            tmp_Stoch_loss_tables[,(tmp_class):=NULL] 
            
            tmp_breaks<-c(0,cumsum(tmp_positions_class[[tmp_class]])/sum(as.numeric(tmp_positions_class[[tmp_class]])))
            tmp_positions_class<-as.integer(as.character(cut(runif(length(tmp_indices)),tmp_breaks,labels=tmp_labels,include.lowest=TRUE)))
            tmp_positions[tmp_indices,] <- cbind(Position=tmp_positions_class,tmp_Stoch_loss_tables[tmp_positions_class,c("LAT","LON","PROFILE","TNT_SECONDARY_FLOOR")]) 
            
          }
          
          if(peril_type=="TE"){
            
            tmp_to_delete <- setdiff(weights_classes,unique(table_TNT_simulated$TNT_simulated_class))
            tmp_Stoch_loss_tables[,(tmp_to_delete):=NULL] 
            
          }
          
          tmp_positions <- as.data.table(tmp_positions)
          tmp_positions$TNT_ref <- TNT_simulated
          
          tmp_Stoch_loss_tables$PROFILE=NULL
          
          l_tmp<-(tmp_positions$TNT_SECONDARY_FLOOR>TNT_floor) & (tmp_positions$TNT_ref<tmp_positions$TNT_SECONDARY_FLOOR)
          tmp_positions$TNT_ref[l_tmp]<-tmp_positions$TNT_SECONDARY_FLOOR[l_tmp]
          tmp_positions[,PROFILE:=NULL]
          
          
          
          
          # interpolation can be based either on linear or monotonic cubic spline interpolation
          if (YELT_interpolation!="spline"){
            
            #getting the upper and lower bound at the considered epicenter for linear interpolation
            tmp_positions$inf <- cut(tmp_positions$TNT_ref,sort(unique(tmp_Stoch_loss_tables$TNT)),labels = FALSE)+tmp_positions$Position-1
            tmp_positions$sup <- tmp_positions$inf+1
            
            tmp_cols <- setdiff(colnames(tmp_Stoch_loss_tables), c("LAT", "LON","Lat_lon","TNT","TNT_SECONDARY_FLOOR"))
            t_min <-  tmp_Stoch_loss_tables[tmp_positions$inf,]
            t_max <- tmp_Stoch_loss_tables[tmp_positions$sup,]
            
            TNT_all <- cbind(t_min$TNT, tmp_positions$TNT_ref, t_max$TNT)
            
            #linear interpolation
            interpol <- t_min[,..tmp_cols]+(t_max[,..tmp_cols]-t_min[,..tmp_cols])/(TNT_all[,3]- TNT_all[,1])*(TNT_all[,2]-TNT_all[,1])
            
            
            if (YELT_interpolation=="x_log_linear"){ 
              # Same formula but with a log transformation on the TNT values. Warnings are disabled as there are zero values leading to NAs when log-transformed.
              defaultW <- getOption("warn")
              options(warn=-1)
              interpol2 <- t_min[,..tmp_cols]+(t_max[,..tmp_cols]-t_min[,..tmp_cols])/(log(TNT_all[,3])- log(TNT_all[,1]))*(log(TNT_all[,2])-log(TNT_all[,1]))
              interpol2[is.na(interpol2)] <- 0
              options(warn=defaultW)
              # Then take the maximum of regular linear and x-log-transformed interpolation
              interpol <- pmax(interpol,interpol2)
            }
            
            yearly_sim <- rbind(yearly_sim,cbind(t_min[,c("LAT","LON")],"TNT"=TNT_all[,2],interpol))   
            rm(tmp_positions,t_min,t_max,TNT_all,interpol,tmp_Stoch_loss_tables)
            
            
          }else{
            # case cubic spline
            
            tmp_cols <- setdiff(colnames(tmp_Stoch_loss_tables), c("LAT", "LON","TNT","Lat_lon","TNT_SECONDARY_FLOOR"))
            tmp_Stoch_loss_tables[,lapply(.SD,function(l) l ),.SDcols=tmp_cols,by=Lat_lon]
            
            tmp_positions[,Position:=NULL][,TNT_SECONDARY_FLOOR:=NULL]
            tmp_positions[,Lat_lon:=paste(LAT,LON,sep=" ")]
            tmp_positions[,N:=.I]
            setkey(tmp_positions,Lat_lon,TNT_ref)
            
            # monotonic cubic splin are assessed and interpolated for each loss column individually
            epicenter_list<-tmp_positions[,.N,by=Lat_lon][,Lat_lon]
            
            tm<-Sys.time()
            res<-sapply(epicenter_list, function(s)
              get_spline(
                Stoch_loss=tmp_Stoch_loss_tables[Lat_lon==s,],
                epicenter=s,
                loss_cols=tmp_cols,
                sampling=tmp_positions[Lat_lon==s,TNT_ref]),
              simplify=FALSE)
            print(Sys.time()-tm)
            
            res<-rbindlist(res)
            setkey(res,Lat_lon,TNT_ref)	
            
            tmp_positions<-tmp_positions[res,on=c(Lat_lon="Lat_lon",TNT_ref="TNT_ref"),mult="first"][order(N)]
            tmp_positions[,Lat_lon:=NULL][,N:=NULL]
            setnames(tmp_positions,"TNT_ref","TNT")
            
            yearly_sim <- rbind(yearly_sim,tmp_positions)  
            rm(tmp_positions,res,tmp_Stoch_loss_tables)	
            
          } 
          
        } 
        flush.console()    
        gc()
        
        print("OK")  
        end = Sys.time()
        print(end - start)
        
        # adds losses from simulated zones, re-order back to random order and add year ID 
        colnames(yearly_sim)[colnames(yearly_sim)=="TNT_ref"]="TNT"
        yearly_sim<-cbind(AREA=as.character(sim_zones[sim_zones_ord]),yearly_sim)
        yearly_sim<-yearly_sim[order(sim_zones_ord),,drop=FALSE]
        yearSim<-rep.int(x=1:n_trial,times=n_sim)
        yearly_sim<-cbind(YEAR=yearSim,yearly_sim)
        
        
        # retrieves years with zero events sampled and binds them to the results
        null_year<-setdiff(1:n_trial,unique(yearSim))
        print(ncol(yearly_sim))
        null_year_sim<-setNames(data.frame(matrix(0,ncol = ncol(yearly_sim), nrow = length(null_year))),colnames(yearly_sim))
        null_year_sim$YEAR<-null_year                                             
        yearly_sim<-rbind(yearly_sim,null_year_sim)      
        tmp<-yearly_sim$AREA==0
        yearly_sim$AREA[tmp]<-"No_Attacks"
        
        
        # reorders final tab w. regards to YEAR, adds unique eventID and reorder tab columns
        yearly_sim<-yearly_sim[order(YEAR),]
        yearly_sim<-cbind(EVENTID=start_event_id:(nrow(yearly_sim)+start_event_id-1),yearly_sim)
        colnames(yearly_sim)
        
        # apply projection factor and DQ on simulated losses
        tmp<-setdiff(colnames(yearly_sim),c("YEAR","EVENTID","LAT","LON", "TNT","AREA"))
        yearly_sim[,(tmp):=lapply(.SD,`*`,DQR_factor),.SDcols=tmp]
        
        # str(yearly_sim)
        
        # assess total loss at event ID
        yelt_sim<-yearly_sim[,c("YEAR","EVENTID","LAT","LON", "TNT","AREA")]
        yearly_sim$TOTAL_LOSS<-rowSums(yearly_sim[,..tmp])
        yelt_sim[,TOTAL_LOSS:=yearly_sim[,TOTAL_LOSS]]
        
        # nullifies eventID losses who's total loss is below loss_materiality_treshold
        tmp<-setdiff(colnames(yearly_sim),c("YEAR","EVENTID","AREA","LAT","LON", "TNT"))
        yelt_sim<-yelt_sim[TOTAL_LOSS<loss_materiality_treshold,TOTAL_LOSS:=0]
        yearly_sim[TOTAL_LOSS<loss_materiality_treshold,(tmp):=lapply(.SD,`*`,0),.SDcols=tmp]   
        
        
        # get sensi loss summary 
        yearly_summary<-list()
        
        # if run mode = Sensitivities
        if (Mode=="Sensitivities"){
          
          # get YELT summary results
          yearly_summary<-get_sim_QT(yearly_sim,0.995)
          tmp<-c("Mean"=yearly_summary[["Mean"]],"Var"=yearly_summary[["Scen_VaR"]],"TVar"=yearly_summary[["Scen_TVaR"]])
          tmp<-data.frame(t(c(Area=paste(runID,Macro_Zone,sep="_"),Sim_size=n_trial,tmp)))
          
          # For AOC : only write it for Central step
          if(id_run == "Central"){
            fwrite(tmp,file=paste(paste(path_full_YELT,"/Macro_Zones/",runID,sep=""),"YELT_PureProperty_stochastic_convergence_sensitivity.csv",sep="_"),row.names=FALSE,sep=",",dec=".",append=TRUE)
          }
          
          # build sensitivities final result tab                                        
          tmp<-list(list(YELT=yelt_sim,YELT_data=list(),YELT_summary=yearly_summary))
          names(tmp)<-paste(n_trial,"trials",sep="_")
          Zones_simu_area<-c(Zones_simu_area,tmp)                                                   
          
        }else if (Mode=="YELT"){
          
          # instruction block to be updated to export full YELT by separate segments view // currently gives full YELT at aggregated segment view only.
          
          # build sensitivities final result tab                                        
          yearly_summary<-get_sim_QT(yearly_sim,0.995)
          tmp<-c("Mean"=yearly_summary[["Mean"]],"Var"=yearly_summary[["Scen_VaR"]],"TVar"=yearly_summary[["Scen_TVaR"]])
          tmp<-data.frame(t(c(Area=paste(runID,Macro_Zone,sep="_"),Sim_size=n_trial,tmp)))
          
          # For AOC : only write it for Central step
          if(id_run == "Central"){
            fwrite(tmp,file=paste(paste(path_full_YELT,"/Macro_Zones/",runID,sep=""),"YELT_PureProperty_full_size_simulated_KPI.csv",sep="_"),row.names=FALSE,sep=",",dec=".",append=TRUE)
            fwrite(yearly_summary$Scen_detail,file=paste(paste(path_full_YELT,"/Macro_Zones/",runID,"_",Macro_Zone,sep=""),formatC(n_trial, format = "e",digits = 0),"YELT_PureProperty_full_size_99.5_Scenario_detail.csv",sep="_"),sep=",",dec=".",row.names=FALSE,append=FALSE)
          }
          
          tmp<-list(list(YELT=yelt_sim,YELT_data=yearly_sim,YELT_summary=yearly_summary))
          names(tmp)<-paste(n_trial,"trials",sep="_")
          Zones_simu_area<-c(Zones_simu_area,tmp)
          
          rm(tmp)
          gc()
          
          # For AOC : only write it for Central step
          if(id_run == "Central"){
            tmp_name<-paste(global_output,paste(runID,Macro_Zone,"MM_Frequency_simulated_correlation.csv",sep=" - "),sep="/")
            file.copy(from=tmp_name,to=paste(path_full_YELT,"/Macro_Zones/",basename(tmp_name),sep=""),recursive=FALSE)
            unlink(tmp_name)
          }
          
          
        }
        print(paste(runID,Macro_Zone,"YELT",n_trial,"simulation complete",sep=" "))
        print(Sys.time()-tm2)
        flush.console()
        
      } # end n_trial
      

      Zones_simu_area<-list(Zones_simu_area)
      names(Zones_simu_area)<-Macro_Zone
      Zones_simu_results<-c(Zones_simu_results,Zones_simu_area)
      
      
      print(paste(runID,Macro_Zone,"YELT simulation complete",sep=" "))
      print(Sys.time()-tm1)
      
    } # end Macro_Zone loop
    
    
    # at this stage, save YELT and all validation files at diversified macro_zone level
    if (Mode=="YELT"){
      
      # aggregates all Macro_zone into one single YELT at runID level
      yearly_sim<-lapply(Zones_simu_results,function(l) l[[1]][["YELT_data"]])
      yearly_sim<-do.call("rbind",yearly_sim)
      rm(Zones_simu_results)
      gc()
      
      # normalizes events that have no attack
      #print(length(unique(yearly_sim$YEAR)))
      yearly_sim<-yearly_sim[yearly_sim$AREA!="No_Attacks",]
      
      null_year<-setdiff(1:N_trials,unique(yearly_sim$YEAR))
      
      null_year_sim<-setNames(data.frame(matrix(0,ncol = ncol(yearly_sim), nrow = length(null_year))),colnames(yearly_sim))
      null_year_sim$YEAR<-null_year                                             
      yearly_sim<-rbind(yearly_sim,null_year_sim)      
      tmp<-yearly_sim$AREA==0
      yearly_sim$AREA[tmp]<-"No_Attacks"
      
      # reorder final YELT for the current runID
      yearly_sim<-yearly_sim[order(yearly_sim$YEAR),]
      yearly_sim$EVENTID<-start_event_id:(nrow(yearly_sim)+start_event_id-1)
      Macro_Zones_simu_results[[runID]] <- yearly_sim
      # prepares additional tabs
      print(length(unique(yearly_sim$YEAR)))
      
    }
    
  } # end runID loop
  
  print("Total elapsed time:")
  print(Sys.time()-tm0)
  return(Macro_Zones_simu_results)
}
