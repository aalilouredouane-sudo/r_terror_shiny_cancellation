# For AOC : hazard generation for AoC Steps 
if(id_run == "4" | id_run == "5"){
  tmp_csv_old <- list.files(old_hazard_gen,pattern=".csv",full.names=TRUE)
  tmp_csv_new <- list.files(new_hazard_gen,pattern=".csv",full.names=TRUE)
  
  freq_csv <- tmp_csv_new[grep("Frequency",tmp_csv_new)]
  sev_csv  <- tmp_csv_old[grep("Severity",tmp_csv_old)]
  
  freq <- list()
  sev  <- list()
  
  for (freq_tmp in freq_csv){
    freq_name <- gsub(".csv","",basename(freq_tmp))
    freq_name <- sapply(freq_name,function(l) {l<-strsplit(l,"_");l[[1]][length(l[[1]])]})
    freq_tmp  <- read.csv(freq_tmp,header=TRUE,row.names=1)
    freq_tmp  <- as.matrix(freq_tmp)
    
    # test freq function
    print(paste("Frequency generator mean for",freq_name))
    print(tryCatch(mean(r_freq(100000,freq_tmp)),error=function(e) "Frequency generator is not inputted correctly"))
    
    freq_tmp       <- list(freq_tmp)
    names(freq_tmp)<- freq_name
    freq           <- c(freq,freq_tmp)
  }
  
  
  for (sev_tmp in sev_csv){
    sev_name <- gsub(".csv","",basename(sev_tmp))
    sev_name <- sapply(sev_name,function(l) {l<-strsplit(l,"_");l[[1]][length(l[[1]])]})
    sev_tmp  <- read.csv(sev_tmp,header=TRUE,row.names=1)  
    
    # test sev function
    print(paste("Severity generator mean for",sev_name))
    print(tryCatch(mean(r_sev(100000,sev_tmp)),error=function(e) "Severity generator is not inputted correctly"))
    
    sev_tmp        <- list(sev_tmp)
    names(sev_tmp) <- sev_name
    sev            <- c(sev,sev_tmp)                                                  
  }
  
  # For AOC : save inputs for AoC
  if(id_run == "4"){
    # save inputs to the right place
    path_hazard <- paste0(global_output,"/Inputs/Hazard/YELT_", id_run)
    dir.create(path_hazard,showWarnings=FALSE,recursive=TRUE)
    
    # hazard
    file.copy(from=freq_csv,to=path_hazard,recursive=TRUE)
    file.copy(from=sev_csv,to=path_hazard,recursive=TRUE)
    
  }else{
    #save inputs to the right place
    path_hazard <- paste0(global_output,"/Inputs/Hazard/YELT_", id_run)
    dir.create(path_hazard,showWarnings=FALSE,recursive=TRUE)
    
    # hazard
    file.copy(from=freq_csv,to=path_hazard,recursive=TRUE)
    file.copy(from=sev_csv,to=path_hazard,recursive=TRUE)
  }
  
  suppressWarnings(rm(freq_csv,sev_csv,tmp_csv,freq_tmp,freq_name))                     
  
  freqs <<- freq #To be different from raster function "freq"
  sev   <<- sev
  
  print("E_load_hazard_generators executed")
  
}else{
  tmp_csv<-list.files(hazard_gen,pattern=".csv",full.names=TRUE)
  
  freq_csv<-tmp_csv[grep("Frequency",tmp_csv)]
  sev_csv<-tmp_csv[grep("Severity",tmp_csv)]
  
  freq<-list()
  sev <-  list()
  
  for (freq_tmp in freq_csv){
    freq_name<-gsub(".csv","",basename(freq_tmp))
    freq_name<-sapply(freq_name,function(l) {l<-strsplit(l,"_");l[[1]][length(l[[1]])]})
    freq_tmp<-read.csv(freq_tmp,header=TRUE,row.names=1)
    freq_tmp<-as.matrix(freq_tmp)
    
    # test freq function
    print(paste("Frequency generator mean for",freq_name))
    print(tryCatch(mean(r_freq(100000,freq_tmp)),error=function(e) "Frequency generator is not inputted correctly"))
    
    freq_tmp<-list(freq_tmp)
    names(freq_tmp)<-freq_name
    freq<-c(freq,freq_tmp)
  }
  
  
  for (sev_tmp in sev_csv){
    sev_name<-gsub(".csv","",basename(sev_tmp))
    sev_name<-sapply(sev_name,function(l) {l<-strsplit(l,"_");l[[1]][length(l[[1]])]})
    sev_tmp<-read.csv(sev_tmp,header=TRUE,row.names=1)  
    
    # test sev function
    print(paste("Severity generator mean for",sev_name))
    print(tryCatch(mean(r_sev(100000,sev_tmp)),error=function(e) "Severity generator is not inputted correctly"))
    
    sev_tmp<-list(sev_tmp)
    names(sev_tmp)<-sev_name
    sev<-c(sev,sev_tmp)                                                  
  }
  
  
  # For AOC : save inputs for Aoc
  path_hazard <- paste0(global_output,"/Inputs/Hazard/YELT_", id_run)
  dir.create(path_hazard,showWarnings=FALSE,recursive=TRUE)
  
  # hazard
  file.copy(from=freq_csv,to=path_hazard,recursive=TRUE)
  file.copy(from=sev_csv,to=path_hazard,recursive=TRUE)      
  
  suppressWarnings(rm(freq_csv,sev_csv,tmp_csv,freq_tmp,freq_name))

  freqs <<- freq #To be different from raster function "freq"
  sev   <<- sev
  
  print("E_load_hazard_generators executed")
}


