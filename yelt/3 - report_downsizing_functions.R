AEP_OEP_per_lob <- function(tmp_table, tmp_cols, n_year){
  
  summary_property_table_bis_OEP <- NULL
  summary_property_table_bis_AEP <- NULL
  
  for(names in tmp_cols){
    cols <- c(names,"YEAR")
    table <- tmp_table[,..cols]
    colnames(table)[1] <- "TOTAL_LOSS"
    yearly_sto<-table[,.(Gross_AEP=sum(TOTAL_LOSS),Gross_OEP=max(TOTAL_LOSS)),keyby=.(YEAR)]
    yearly_sto_AEP<-setorder(yearly_sto,"Gross_AEP")
    l_tmp <-order(yearly_sto_AEP$Gross_AEP)[ceiling(n_year*(1-1/RP))]
    tmp <-yearly_sto_AEP[l_tmp,Gross_AEP]
    tmp_mean_AEP <- mean(yearly_sto$Gross_AEP)
    tmp_sd_AEP <- sd(yearly_sto$Gross_AEP)
    tmp_frequency_pos <- sum(yearly_sto$Gross_AEP>0)/n_year
    summary_property_table_bis_AEP <- cbind(summary_property_table_bis_AEP,c(tmp_mean_AEP,tmp_sd_AEP,tmp_frequency_pos,tmp))
    
    yearly_sto_OEP<-setorder(yearly_sto,"Gross_OEP")
    l_tmp<-order(yearly_sto_OEP$Gross_OEP)[ceiling(n_year*(1-1/RP))]
    tmp<-cbind(Gross_OEP=yearly_sto_OEP[l_tmp,Gross_OEP])
    summary_property_table_bis_OEP <- cbind(summary_property_table_bis_OEP,tmp)       
  }
  
  colnames(summary_property_table_bis_AEP) <-  paste("AEP",tmp_cols)
  summary_property_table_bis_AEP <- data.frame(RP=c("mean AEP","sd AEP", "Non zero frequency",RP),summary_property_table_bis_AEP)
  
  summary_property_table_bis_OEP <- cbind(RP,summary_property_table_bis_OEP)
  colnames(summary_property_table_bis_OEP) <- c("RP",paste("OEP",tmp_cols))
  
  
  return(list(summary_property_table_bis_AEP=summary_property_table_bis_AEP,summary_property_table_bis_OEP=summary_property_table_bis_OEP))  
  
}


AEP_OEP_per_lob_segment <-function(tmp_table, unique_tmp_lob_names, n_year){
  
  summary_property_table_bis_OEP <- NULL
  summary_property_table_bis_AEP <- NULL
  
  for(unique_names in unique_tmp_lob_names){
    
    cols <- c(grep(unique_names,colnames(tmp_table),value=TRUE),"YEAR")
    table <- tmp_table[,..cols]
    table$TOTAL_LOSS <- rowSums(table[,-"YEAR"])
    yearly_sto<-table[,.(Gross_AEP=sum(TOTAL_LOSS),Gross_OEP=max(TOTAL_LOSS)),keyby=.(YEAR)]
    yearly_sto_AEP<-setorder(yearly_sto,"Gross_AEP")
    l_tmp <-order(yearly_sto_AEP$Gross_AEP)[ceiling(n_year*(1-1/RP))]
    tmp <-yearly_sto_AEP[l_tmp,Gross_AEP]
    tmp_mean_AEP <- mean(yearly_sto$Gross_AEP)
    tmp_sd_AEP <- sd(yearly_sto$Gross_AEP)
    tmp_frequency_pos <- sum(yearly_sto$Gross_AEP>0)/n_year
    summary_property_table_bis_AEP <- cbind(summary_property_table_bis_AEP,c(tmp_mean_AEP,tmp_sd_AEP,tmp_frequency_pos,tmp))
    
    yearly_sto_OEP<-setorder(yearly_sto,"Gross_OEP")
    l_tmp<-order(yearly_sto_OEP$Gross_OEP)[ceiling(n_year*(1-1/RP))]
    tmp<-cbind(Gross_OEP=yearly_sto_OEP[l_tmp,Gross_OEP])
    summary_property_table_bis_OEP <- cbind(summary_property_table_bis_OEP,tmp)                   
  }
  
  colnames(summary_property_table_bis_AEP) <-  paste("AEP",unique_tmp_lob_names)
  summary_property_table_bis_AEP <- data.frame(RP=c("mean AEP","sd AEP", "Non zero frequency",RP),summary_property_table_bis_AEP)
  
  summary_property_table_bis_OEP <- cbind(RP,summary_property_table_bis_OEP)
  colnames(summary_property_table_bis_OEP) <- c("RP",paste("OEP",unique_tmp_lob_names))
  
  
  return(list(summary_property_table_bis_AEP=summary_property_table_bis_AEP,summary_property_table_bis_OEP=summary_property_table_bis_OEP))  
  
}


catfile_segment  <-function(catfile,unique_lobs_name,start_ev){
  
  tmp_catfile <- NULL
  
  for(lob in unique_lobs_name){
    tmp_cols <-grep(lob,x=colnames(catfile),value=TRUE)
    tmp_catfile <- cbind(tmp_catfile,rowSums(catfile[,..tmp_cols]))
    
  } 
  colnames(tmp_catfile) <- unique_lobs_name
  tmp_catfile <- cbind(catfile[,c("EVENTID","YEAR","TNT","AREA")],tmp_catfile)
  tmp_catfile$EVENTID <- start_ev:(nrow(tmp_catfile)+start_ev-1)
  tmp_catfile$YEAR <- rep.int(x=1:catfile_target_size,times=as.numeric(table(tmp_catfile$YEAR)))
  tmp_non_nul_event <- rowSums(tmp_catfile[,..unique_lobs_name])>0
  tmp_catfile <- tmp_catfile[tmp_non_nul_event,]
  
  return(tmp_catfile)  
}


AEP_per_city <- function(tmp_YELT){
  RP<-c(2,5,10,20,25,50,100,200,500,1000)  
  #load and retreat cities database from package maps 
  data(world.cities)
  cities_full <- world.cities
  cities_full$city <- as.character(cities_full$name)
  cities_full$name <- paste(cities_full$city,cities_full$country.etc,sep = "-")
  N <-  50000
  cities <-  filter(cities_full, pop >= N)
  cities <-  dplyr::select(cities, name, lat, long)
  
  #If duplicated values for city name x country, we denote (a), (b) etc...
  i <- 1
  original_cities <- cities$name
  
  while(sum(duplicated(cities$name))!=0){
    
    cities$name[duplicated(cities$name)] <- paste(original_cities[duplicated(cities$name)],paste("(",letters[i+1],")",sep=""),sep="")  
    i=i+1  
    
  }
  
  data <- tmp_YELT
  original_years <- unique(data$YEAR)
  original_lobs <- setdiff(colnames(data),c("EVENTID","YEAR","AREA","LAT","LON","TNT","TOTAL_LOSS"))
  data <- data[!(LAT==0 & LON==0)]
  data.table::setnames(data,c("LAT","LON"),c("Latitude","Longitude"))
  
  
  # classification using knn, preparing classification
  knnClassifier <-  createTree(cities,columns=c(2,3)) # columns 2 and 3 are latitude and longitude
  # classification of the sites using nearest neighbor
  data_classified <-  data.table(mutate(data, city=cities$name[knnLookup(knnClassifier, data$Latitude, data$Longitude, k=1)])) # adding the city to each row
  
  AEP_per_city <- data.table(matrix(0,nrow = length(unique(data_classified$city)),ncol=1+length(RP)))
  AEP_per_city <- cbind(City=unique(data_classified$city),AEP_per_city)
  colnames(AEP_per_city)[2:ncol(AEP_per_city)] <- c("mean AEP",RP)
  
  for(tmp_city in names(table(data_classified$city))){
    tmp_data <- data_classified[city==tmp_city,.(YEAR,TOTAL_LOSS,city)]  
    missing_years <- setdiff(original_years,unique(tmp_data$YEAR))
    tmp_data <- rbind(tmp_data,data.table(YEAR=missing_years,TOTAL_LOSS=0,city=tmp_city))
    tmp_AEP_city <- tmp_data[,.(AEP=sum(TOTAL_LOSS)),keyby=YEAR]
    AEP_per_city[City==tmp_city,]$`mean AEP` <- mean(tmp_AEP_city$AEP)
    AEP_per_city[City==tmp_city,3:ncol(AEP_per_city)] <- as.list(sort(tmp_AEP_city$AEP,decreasing = TRUE)[ceiling(nrow(tmp_AEP_city)*1/RP)])
    
  }
  
  city_and_lobs <- expand.grid(names(table(data_classified$city)),original_lobs)
  colnames(city_and_lobs) <- c("City","LoB")
  city_and_lobs$City <- as.character(city_and_lobs$City) ; city_and_lobs$LoB <- as.character(city_and_lobs$LoB)
  AEP_per_city_lob <-data.table(city_and_lobs)
  AEP_per_city_lob <- cbind(AEP_per_city_lob,data.table(matrix(0,ncol = 1+length(RP),nrow = nrow(AEP_per_city_lob))))
  colnames(AEP_per_city_lob) <- c("City","LoB","mean AEP",RP)
  
  
  
  for(k in 1:nrow(city_and_lobs)){
    tmp_cols <- c("YEAR",city_and_lobs$LoB[k])
    tmp_data <- data_classified[city==city_and_lobs$City[k],..tmp_cols]
    colnames(tmp_data) <- c("YEAR","TOTAL_LOSS")
    missing_years <- setdiff(original_years,unique(tmp_data$YEAR))
    missing_table <- data.table(missing_years,0)
    colnames(missing_table) <- colnames(tmp_data)
    tmp_data <- rbind(tmp_data,missing_table)
    tmp_AEP_city_lob <- tmp_data[,.(AEP=sum(TOTAL_LOSS)),keyby=YEAR]
    AEP_per_city_lob[k,3:ncol(AEP_per_city_lob)] <- as.list(c(mean(tmp_AEP_city_lob$AEP),sort(tmp_AEP_city_lob$AEP,decreasing = TRUE)[ceiling(nrow(tmp_AEP_city_lob)*1/RP)]))
    
  }
  
  
  return(list(AEP_per_city=AEP_per_city,AEP_per_city_lob=AEP_per_city_lob))
  
}



from_clymene_to_lob_catfile <- function(Clymene_catfile,mapping_clymene_catfile){
  
  catfile_clymene_lobs <- setdiff(colnames(Clymene_catfile),c("EVENTID","YEAR","AREA","LAT","LON","TNT","TOTAL_LOSS")) 
  segment_and_lobs <- paste(mapping_clymene_catfile$segment,mapping_clymene_catfile$lobstec,sep="_")
  all_segments <- mapping_clymene_catfile$segment
  all_lobstec <- mapping_clymene_catfile$lobstec
  ind_to_keep <- which(!duplicated(segment_and_lobs))
  segment_and_lobs <- segment_and_lobs[ind_to_keep] ; all_segments <- all_segments[ind_to_keep] ; all_lobstec <- all_lobstec[ind_to_keep]
  catfile_steclob <- Clymene_catfile[,.(EVENTID,YEAR,AREA,LAT,LON,TNT,TOTAL_LOSS)]
  #catfile_steclob[,segment_and_lobs] <- 0
  
  for(i in 1:length(segment_and_lobs)){
    tmp_steclob <- segment_and_lobs[i]
    mapped_clymene <- mapping_clymene_catfile[segment==all_segments[i] & lobstec==all_lobstec[i]]$harp_clymene_lob
    #tmp_col <- apply(Clymene_catfile[,..mapped_clymene],1,sum)
    catfile_steclob[,tmp_steclob] <- Clymene_catfile[,rowSums(.SD),.SDcols=mapped_clymene]
    
    
  }
  
  #For AoC ; change in the condition to avoid crash
  try(if(all.equal(catfile_steclob[,rowSums(.SD),.SDcols=segment_and_lobs],catfile_steclob$TOTAL_LOSS)!=TRUE) stop("LoB mapping is not valid, please contact GRM for further information"))
  
  return(catfile_steclob)
  
}



from_ManMade_to_pool_catfile <- function(mapping_clymene_catfile,catfile_ManMade){
  
  Clymene_lobs_name  <- setdiff(colnames(catfile_ManMade),c("EVENTID","YEAR","LAT","LON"))
  Clymene_formated_catfile <- melt(catfile_ManMade,id.vars = c("EVENTID","YEAR"),measure.vars = Clymene_lobs_name,variable.name = "harp_clymene_lob" ,value.name = "Loss")[order(EVENTID)]  
  indices <- which(Clymene_formated_catfile$Loss==0)
  Clymene_formated_catfile <- Clymene_formated_catfile[-indices,]
  cols_mapping <- setdiff(colnames(mapping_clymene_catfile),c("lobstec","segment","harp_clymene_lob"))
  cols_final <- c("EVENTID","YEAR","Loss",cols_mapping)
  Clymene_formated_catfile <- mapping_clymene_catfile[Clymene_formated_catfile,on="harp_clymene_lob"][,..cols_final]
  colnames(Clymene_formated_catfile)[colnames(Clymene_formated_catfile)%in%cols_mapping] <- toupper(colnames(Clymene_formated_catfile)[colnames(Clymene_formated_catfile)%in%cols_mapping])
  
  return(Clymene_formated_catfile)  
  
}

