
get_multiline_losses<-function(sev_n,PML,q_n){
  
  res<-NULL
  for (index in 1:length(sev_n)){
    tmp<-pmin(get.quantile(sev_n[[index]])(q_n[,index]),PML[index])
    res<-cbind(res,tmp)
  }
  
  colnames(res)<-names(sev_n)
  return(res)
  
}


multiline_losses<-function(n,freq_n,sev_n,correl_matrix,PML,missfactor){
  
  lob_names <- colnames(correl_matrix)
  reduced_correl <- reduce_correlation_matrix(as.matrix(correl_matrix))
  Sev_corr_cholesky <- t(chol(reduced_correl[[1]])) 
  
  n_freq<-get.random.number(n,freq_n)
  n_year<-rep.int(x=1:n,times=n_freq)
  n_loss_0<-cbind(Year=n_year,EventID=start_event_id:(length(n_year)+start_event_id-1),matrix(0,nrow=length(n_year),ncol=ncol(Sev_corr_cholesky),dimnames=list(NULL,colnames(Sev_corr_cholesky))))
  n_loss<-cbind(Year=n_year,EventID=start_event_id:(length(n_year)+start_event_id-1),matrix(0,nrow=length(n_year),ncol=ncol(correl_matrix),dimnames=list(NULL,colnames(lob_names))))
  sample<-get_correlated_sample(Sev_corr_cholesky,n_loss_0[,-c(1:2),drop=FALSE])
  #Adjustment v3
  if (!is.null(dim(reduced_correl[[2]]))) {
    sample_temp <- matrix(nrow=nrow(sample),ncol=length(lob_names),0)
    colnames(sample_temp) <- lob_names
    sample_temp [ , match ( colnames(sample),colnames(sample_temp) )  ] <- sample
    for (k in 1:length(reduced_correl[[2]][,1])) {
      sample_temp[,   reduced_correl[[2]][k,2]   ] <- sample[, colnames(sample) == lob_names[ reduced_correl[[2]][k,1] ]   ]
    }
    sample <- sample_temp
    colnames(sample) <- lob_names
  }
  ####
  n_loss[,-c(1:2)]<-as.numeric(get_multiline_losses(sev_n,PML,sample))
  colnames(n_loss)[-c(1:2)] <- colnames(correl_matrix)
  
  # New coding
  n_miss_factor <- matrix(data=NA,nrow=nrow(n_loss),ncol=length(lob_names))
  for (i in 1:length(lob_names)) {
    n_miss_factor [,i] <- rbinom(n=nrow(n_loss),size=1,prob=1-missfactor[i])
  }
  
  n_loss[,-c(1:2)]<-n_loss[,-c(1:2),drop=FALSE]*n_miss_factor
  n_loss<-data.frame(n_loss)
  
  n_loss$Total_Loss<-rowSums(n_loss[,-c(1:2),drop=FALSE])
  return(list(n_loss,sample))
}




get_AEP_OEP<-function(YELT,Lobs,total_trials_incr,n_incr_plus_1,incr,res_CF2){
  
  YELT$Year<-factor(YELT$Year)
  res_fun<-list()
  
  AEP_table <- YELT %>%
    group_by(Year) %>%
    summarize_at(Lobs, sum) %>%
    as.data.table()
  
  OEP_table <- YELT %>%
    group_by(Year) %>%
    summarize_at(Lobs, max) %>%
    as.data.table()
  
  i<-0
  res_fun <- list(length(Lobs))
  for (lob in Lobs){
    i<-i+1
    tmp <- data.frame(Year=AEP_table$Year,AEP=AEP_table %>% dplyr::select(lob),OEP=OEP_table %>% dplyr::select(lob),stringsAsFactors=FALSE)
    tmp$Year <- as.numeric(levels(tmp$Year))[tmp$Year]
    names(tmp) <- c("Year","AEP","OEP")
    tmp<-tmp[order(tmp$Year),]
    rownames(tmp)<-NULL
    res_fun[[i]]<-tmp
  }
  names(res_fun)<-Lobs
  
  return(res_fun)
}

plot_AEP_OEP <- function (Lobs, Main, res_CF2_AEP, res_CF2_OEP  ) {
  nbgraphs <- length(Lobs)
  nbrows <- ceiling(sqrt(nbgraphs))
  nbcol <-  ceiling(nbgraphs/nbrows)
  
  # For AOC : change for Supplementation outputs
  plot_name <- paste0(global_output,paste0("/Outputs/3.Reporting/Supp_",id_run,"/AEP_OEP_plot.png"))
  
  #old_plot_name -------  paste("%OutputFolder%","/Outputs/3.Reporting/",Main$Entity.name,"_",paste(Main$SubEntity,paste("Ren",Main$Target.year,sep=""),Main$MM_name, "ManMade multi-lines losses.png",sep=" - "),sep="")
  
  png(file=plot_name,height=960*nbrows,width=nbcol*960,res=216)
  
  par(mfrow=c(nbrows,nbcol))
  for (lob in Lobs) {
    x_lim<-c(1,2000)
    y_lim<-c(0,ceiling(quantile(res_CF2_AEP[,lob],1-1/max(x_lim))/1e8)*1e8)
    tmp <- res_CF2_AEP
    #    par(mar=c(5.1,5.1,4.1,2.1)+2,mgp=c(5,1,0),oma=c(2,2,2,2))
    plot(x=(1/(1-((1:nrow(tmp))/nrow(tmp)))),y=sort(res_CF2_AEP[,lob]),type="l",log="x",xlim=x_lim,ylim=y_lim,main=paste("Ren",Main$Target.year,paste(" - ManMade",Main$MM_name, "risk",sep=" "), "\n", lob,sep=""),xlab="Return period [y.]",ylab=paste("Loss amount [in ",Main$Unit," units]",sep=""),las=1,cex.axis=0.75,cex.lab=0.85,col="orangered")
    lines(x=(1/(1-((1:nrow(tmp))/nrow(tmp)))),y=sort(res_CF2_OEP[,lob]),col="blue")
    #     grid()
    legend("topleft",legend=c("AEP","OEP"),fill=c("orangered","blue"),cex=0.75)
  } 
  dev.off()  
  return(plot_name)  
}



SMART_trials_incr_plus_1 <- function(total_trials_incr,error_rel,criterion,n) {
  return (round(total_trials_incr*(max(error_rel)/criterion)^2/2,-5))
}


get_correlated_sample<-function(Sev_corr_cholesky, lob_loss){
  variates<-matrix(rnorm(nrow(lob_loss)*ncol(lob_loss),mean=0,sd=1),nrow(lob_loss),ncol(lob_loss))
  variates<-t(Sev_corr_cholesky%*%t(variates))
  variates<-pnorm(variates,mean=0L,sd=1L,lower=TRUE)
  return(variates)
  
}


reduce_correlation_matrix <- function(correlation_matrix_raw) { 
  temp <- list()
  errors <- list()
  reduced_lobs <- c(NA,NA)
  reduced_matrix <- correlation_matrix_raw
  
  ind <- 1
  ind_err <- 1
  ind_lobs <- 1
  
  n <- dim(correlation_matrix_raw)[1]
  #Tests if the matrix is symmetrical
  if (sum(correlation_matrix_raw == t(correlation_matrix_raw)) != length(correlation_matrix_raw)) {
    errors[[ind_err]] <- "the correlation matrix is not symmetrical"
    ind_err <- ind_err +1
  }
  
  #Tests if the matrix is semi definite positive
  if (!is.positive.semi.definite(correlation_matrix_raw)) {
    errors[[ind_err]] <- "the correlation matrix is not positive semi definite i.e cannot be used as a correlation matrix"
    ind_err <- ind_err +1
  }
  
  #Gets fully correlated Lobs indexes, prepares the reduced matrix and tests if the matrix is coherent for these Lobs
  if (n>1){
    for (j in 2:n) {
      for (i in 1:(j-1)) {
        ind_to_delete <- match(rownames(correlation_matrix_raw)[c(i,j)],rownames(reduced_matrix))
        if ( (correlation_matrix_raw[i,j] == 1) & length(na.exclude(ind_to_delete))==2) {
          if( sum(correlation_matrix_raw[i,] == t(correlation_matrix_raw[,j])) != length(correlation_matrix_raw[i,]) ){
            errors[[ind_err]] <- paste("error from the correlation matrix: row",i,"should equal row",j,"as the lobs are assumed to be 100% correlated")
            ind_err <- ind_err +1
          }
          
          temp[[ind]] <- c(i,j)
          ind <- ind+1
          
          if (length(ind_to_delete) == 2) {
            reduced_matrix <- reduced_matrix[-ind_to_delete[2] , -ind_to_delete[2],drop=FALSE ]
            rownames(reduced_matrix) <- colnames(reduced_matrix)
            if (ind_lobs == 1) {
              reduced_lobs <- ind_to_delete
            }else{
              reduced_lobs<- rbind(reduced_lobs, match(rownames(correlation_matrix_raw)[c(i,j)],rownames(correlation_matrix_raw)) )
            }
            ind_lobs <- ind_lobs+1
          }
        }
      }
    }
    
    if(!is.matrix(reduced_lobs)){
      reduced_lobs <- t(as.matrix(reduced_lobs))
    }
    
  }else{
    reduced_lobs<-rownames(correlation_matrix_raw)
    reduced_matrix<-correlation_matrix_raw
  }
  
  if (ind_err > 1){
    error_mess <- character(0)
    for (k in 1:(ind_err-1)){
      error_mess <- paste(error_mess, " ; error #",k," ==> ",errors[[k]],sep="")
    }
    stop(error_mess)
  }else if (ind_lobs >1){
    rownames(reduced_lobs)=rep("fully_correlated_lobs",nrow(reduced_lobs))
    return (list("reduced_matrix"=reduced_matrix,lobs=reduced_lobs))
  }else{
    return (list("reduced_matrix"=reduced_matrix,lobs=numeric(0)))
  }
  
}

# For AOC : function for YELT step (construction of new maps with old weights)

new_maps_old_weight <- function(old_AREA, new_AREA){
  
  AREA1_def <- old_AREA
  AREA2_def <- new_AREA
  
  all_names <- c(names(old_AREA),names(new_AREA))
  
  names_dup <- all_names[duplicated((all_names))]
  
  #For Grid maps
  if(enable_weights==1){
    if(length(names_dup > 0)){
      #for(i in 1:length(names_dup)){
      for(i in 1:length(names_dup)){
        AREA2_def[[i]] <- AREA2_def[[i]] %>% 
          left_join(AREA1_def[[i]], by = c("LAT", "LON")) %>% 
          mutate(WEIGHT = coalesce(WEIGHT.y, WEIGHT.x)) %>%
          rename(PROFILE = PROFILE.x)
        
        AREA2_def[[i]] <- AREA2_def[[i]][, .(LAT, LON, PROFILE, WEIGHT)]
      }
    } 
  }

  AREA <- AREA2_def
  
  return (AREA)
}