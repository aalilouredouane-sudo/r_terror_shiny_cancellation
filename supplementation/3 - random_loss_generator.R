

yearly_complete=list()
names_run=names(param_supplement)[names(param_supplement)!="I.Main"]
dir_target_reporting<-list()
empirical_correlation_matrix<-list()
empirical_correlation_matrix_mf <- list()
# load(file="C:/Users/g-bard/Downloads/Terror Shiny/Inputs/test.Rdata")

print("Random loss generator")
for(run in names_run){
  
  #using the corresponding run parameters 
  I.Frequency <- param_supplement[[run]]$I.Frequency
  O.Frequency <- param_supplement[[run]]$O.Frequency
  I.Severity<- param_supplement[[run]]$I.Severity
  O.Severity <- param_supplement[[run]]$O.Severity 
  YELT_pos<-param_supplement[[run]]$YELT_pos
  YELT_no_loss<-param_supplement[[run]]$YELT_no_loss
  YELT_no_attacks<-param_supplement[[run]]$YELT_no_attacks	
  
  
  # define constant
  RP<-c(2,3,5,7,10,11,13,14,17,20,25,33,50,100,111,125,143,167,200,250,333,500,1000,2000,10000)
  RP2<-c(1:1000,2000)
  freq_n<-I.Severity$Scenarios$Freq
  
  # Reorders the Lobs information
  names_to_sort <- unlist(lapply(I.Severity$Scenarios$LoBs,function(l) l$LoB))
  lob_order <-   match(colnames(I.Severity$Scenarios$Severity_correlation),names_to_sort)
  
  tmp <- list()	  
  i<-1
  for (i in 1:length(I.Severity$Scenarios$LoBs)) {
    tmp[[i]] <- I.Severity$Scenarios$LoBs[[lob_order[i]]]
  }
  
  I.Severity$Scenarios$LoBs <- tmp
  
  
  # Re-ordering is finished -- Resume to preparation of Freq and Sev ---
  sev_n<-lapply(I.Severity$Scenarios$LoBs,function(l) l$Sev)
  lob_freq_param <- lapply(I.Severity$Scenarios$LoBs,function(l) cbind(get.parameter(l$Freq$Freq)))
  names(sev_n)<-unlist(lapply(I.Severity$Scenarios$LoBs,function(l) l$LoB))
  I.Severity$Scenarios$Sev<-sev_n
  
  # extract missfactor
  missfactor<-I.Main$MLScenarios$Miss_factors[,2]
  
  # Assign the correl matrix to the variable correl_matrix
  correl_matrix<-I.Severity$Scenarios$Severity_correlation
  PML<-I.Main$MLScenarios$PML[,2]
  
  # get simulated YELT --- adjustment v3
  Loss_RP_n <- NULL
  Loss_RP_n2 <- NULL
  RP_tmp <- c(100,200)
  
  if (get.name(freq_n) == "NegBin") {
    for (i in 1:length(lob_freq_param)) {
      param1 <- lob_freq_param[[i]][1]
      param2 <- lob_freq_param[[i]][2]
      Loss_RP_n <- c(Loss_RP_n, list(cbind(RP_tmp, pmin( get.quantile(sev_n[[i]])( (1- param2*(1-1/RP_tmp)^(-1/param1))/ (1-param2) ),PML[i]))))
    }
    
  } else {
    for (i in 1:length(lob_freq_param)) {
      lambda <- lob_freq_param[[i]][1]
      Loss_RP_n <- c(Loss_RP_n, list(cbind(RP_tmp, pmin(get.quantile(sev_n[[i]])( 1+log(1-1/RP_tmp)/lambda ),PML[i]   ))))
    }
  }	
  
  #Adding the non property losses to the YELT
  
  #variables n?cessaires 
  ##correl_matrix=matrice de correl non property
  ##corr_prop_oth = correlation entre property et les autres
  
  yearly_sim=YELT_pos
  colnames(yearly_sim)[which(tolower(colnames(yearly_sim))=="year")]="Year"
  # print(tail(yearly_sim))
  
  #generation of the total correlation matrix
  correl_matrix_tot=correl_matrix
  tmp_names=colnames(correl_matrix)
  correl_matrix_tot=cbind(correl_matrix_tot,rep(corr_prop_oth,ncol(correl_matrix_tot)))
  correl_matrix_tot=as.matrix(rbind(correl_matrix_tot,c(rep(corr_prop_oth,ncol(correl_matrix)),1)))
  colnames(correl_matrix_tot)=c(tmp_names,"Property")
  rownames(correl_matrix_tot)=colnames(correl_matrix_tot)
  
  #Cholesky decomposition
  reduced_correl <- reduce_correlation_matrix(as.matrix(correl_matrix_tot))
  Sev_corr_cholesky <- t(chol(reduced_correl[[1]])) 
  
  
  #generation of the severity-correlated sample (no miss factor involved)
  n_loss_0=matrix(0,nrow=nrow(yearly_sim),ncol=ncol(Sev_corr_cholesky))
  colnames(n_loss_0)=colnames(Sev_corr_cholesky)
  sample<-get_correlated_sample(Sev_corr_cholesky,n_loss_0)
  empirical_correlation_matrix[[run]]<-cor(qnorm(sample,mean=0L,sd=1L,lower=TRUE))
  
  #Adjustment v3
  if (!is.null(dim(reduced_correl[[2]]))) {
    sample_temp <- matrix(nrow=nrow(sample),ncol=length(colnames(correl_matrix_tot)),0)
    colnames(sample_temp) <- colnames(correl_matrix_tot)
    sample_temp [ , match ( colnames(sample),colnames(sample_temp) )  ] <- sample
    for (k in 1:length(reduced_correl[[2]][,1])) {
      sample_temp[,   reduced_correl[[2]][k,2]   ] <- sample[, colnames(sample) == colnames(correl_matrix_tot)[ reduced_correl[[2]][k,1] ]   ]
    }
    sample <- sample_temp
    colnames(sample) <- colnames(correl_matrix_tot)
  }
  
  sample=sample[order(sample[,ncol(sample)]),]
  n_loss<-get_multiline_losses(sev_n,PML,sample[,-ncol(sample),drop=FALSE])
  colnames(n_loss) <- colnames(correl_matrix_tot)[-ncol(correl_matrix_tot)]
  
  #we complete the yearly_loss table with the non property losses
  yearly_sim=cbind(yearly_sim,n_loss[rank(yearly_sim$TOTAL_LOSS,ties.method="first"),,drop=FALSE])
  
  
  #		#miss factor 
  #		n_miss_factor <- matrix(data=NA,nrow=nrow(yearly_sim),ncol=ncol(correl_matrix))
  #		for (i in 1:length(names(correl_matrix))) {
  #		  n_miss_factor [,i] <- rbinom(n=nrow(n_loss),size=1,prob=1-missfactor[i])
  #		}
  #		
  #		tmp_col=colnames(correl_matrix)
  #		yearly_sim=	as.data.frame(yearly_sim)
  #		yearly_sim[,tmp_col]=yearly_sim[,tmp_col]*n_miss_factor
  #		yearly_sim=as.data.table(yearly_sim)
  #		
  #		
  # correlated miss factors
  # mf_correlation <- 0.9999
  
  #Cholesky decomposition
  correl_matrix_mf <- matrix(data=mf_correlation,nrow=nrow(correl_matrix),ncol=ncol(correl_matrix)) # Dimension is based on the severity correlation matrix
  diag(correl_matrix_mf) <- 1
  colnames(correl_matrix_mf) <- names(correl_matrix)
  rownames(correl_matrix_mf) <- names(correl_matrix)
  reduced_correl_mf <- reduce_correlation_matrix(as.matrix(correl_matrix_mf))
  Sev_corr_cholesky_mf <- t(chol(reduced_correl_mf[[1]])) 
  
  
  #generation of the correlated sample
  n_miss_factor_0=matrix(0,nrow=nrow(yearly_sim),ncol=ncol(Sev_corr_cholesky_mf))
  colnames(n_miss_factor_0)=colnames(Sev_corr_cholesky_mf)
  sample_mf<-get_correlated_sample(Sev_corr_cholesky_mf,n_miss_factor_0)
  empirical_correlation_matrix_mf[[run]]<-cor(qnorm(sample_mf,mean=0L,sd=1L,lower=TRUE))
  
  
  n_miss_factor <- n_miss_factor_0
  for (i in 1:ncol(n_miss_factor_0)) {
    n_miss_factor [sample_mf[,i]>missfactor[i],i] <- 1
  }
  
  
  tmp_col=colnames(correl_matrix)
  yearly_sim=	as.data.frame(yearly_sim)
  yearly_sim[,tmp_col]=yearly_sim[,tmp_col]*n_miss_factor
  yearly_sim=as.data.table(yearly_sim)
  
  
  
  # prepare zero event or zero loss years to be merged back. If null, an empty matrix is prepared.
  if(is.null(YELT_no_attacks)){
    YELT_no_attacks<-yearly_sim[0,]
  }else{
    YELT_no_attacks=cbind(YELT_no_attacks,matrix(0,nrow=nrow(YELT_no_attacks),ncol=ncol(yearly_sim)-ncol(YELT_no_attacks)))
    colnames(YELT_no_attacks)=colnames(yearly_sim)
  }
  
  if(is.null(YELT_no_loss)){
    YELT_no_loss<-yearly_sim[0,]
  }else{
    YELT_no_loss=cbind(YELT_no_loss,matrix(0,nrow=nrow(YELT_no_loss),ncol=ncol(yearly_sim)-ncol(YELT_no_loss)))
    colnames(YELT_no_loss)=colnames(yearly_sim)
  }
  
  ##CHECK AEP
  
  #CREATION REPORTING
  RP_tmp <- c(100,200)
  Scenarios_RP<-data.frame(LoB=names(sev_n),RP1=NA,Loss_RP1=NA,Mod_Loss_RP1=NA,RP2=NA,Loss_RP2=NA,Mod_Loss_RP2=NA,RP_Criterion=RP_tmp[2],Loss_RP_Criterion=NA,Mod_Loss_RP_Criterion=NA)
  if ( length(lob_names_fit) >0) {
    tmp_scenarios <- I.Main$MLScenario$Scenarios[,c("LoBName","RP1","Loss_RP1","RP2","Loss_RP2")]
    tmp_agg <- tmp_scenarios
  }
  if ( length(lob_names_custom) >0) {
    tmp_custom <- data.frame(cbind(lob_names_custom,RP_tmp[1],as.numeric(0),RP_tmp[2],as.numeric(0)),stringsAsFactors=FALSE)
    names(tmp_custom) <- c("LoBName","RP1","Loss_RP1","RP2","Loss_RP2")
    for (lob in lob_names_custom) {
      tmp_custom [match(lob,lob_names_custom),c("Loss_RP1","Loss_RP2")] <- Loss_RP_n [[ match(lob,names(sev_n)) ]][,2]
    }
    if ( length(lob_names_fit) >0) {
      tmp_agg <- rbind(tmp_scenarios,tmp_custom)
    } else { tmp_agg <- tmp_custom}
  }
  
  tmp_all_lobs <- data.frame(cbind(LoB_Name=names(sev_n),RP_Criterion=RP_tmp[2],Loss_RP_Criterion=NA),stringsAsFactors=FALSE)
  for (lob in names(sev_n)) {
    tmp_all_lobs [match(lob,names(sev_n)),"Loss_RP_Criterion"] <- Loss_RP_n [[ match(lob,names(sev_n)) ]][2,2]
  }
  Scenarios_RP[,c("LoB","RP1","Loss_RP1","RP2","Loss_RP2")]<-tmp_agg[match(Scenarios_RP$LoB,tmp_agg$LoBName),]
  Scenarios_RP[,c("Loss_RP1","Loss_RP2","Loss_RP_Criterion")] <- cbind(as.numeric(Scenarios_RP[,"Loss_RP1"])/1e6,as.numeric(Scenarios_RP[,"Loss_RP2"])/1e6,as.numeric(tmp_all_lobs$Loss_RP_Criterion)/1e6)
  rownames(Scenarios_RP)<-Scenarios_RP$LoB
  
  Lobs=colnames(correl_matrix)		
  
  #adding the No Attacks Years
  #adding the attacks without losses    
  
  yearly_sim=rbind(yearly_sim,YELT_no_attacks)
  yearly_sim=rbind(yearly_sim,YELT_no_loss)
  yearly_sim=yearly_sim[order(yearly_sim$Year),]
  yearly_sim=yearly_sim[,-"TOTAL_LOSS"]
  
  #computation of the total loss
  tmp_lob_names<-setdiff(colnames(yearly_sim),c("Year","EVENTID","AREA","LAT","LON", "TNT"))
  yearly_sim$TOTAL_LOSS<-rowSums(yearly_sim[,..tmp_lob_names])
  
  #calculation of AEP/OEP
  res_CF2_raw <- get_AEP_OEP(yearly_sim,Lobs,length(unique(yearly_sim$Year)),0,0,res_CF2_raw)
  
  res_CF2<-lapply(res_CF2_raw,function(l) data.frame(AEP=quantile(l$AEP,1-1/RP2,type=4),OEP=quantile(l$OEP,1-1/RP2,type=4)))
  res_CF2<-do.call(cbind,res_CF2)
  res_CF2<-cbind(RP=RP2,res_CF2)
  rownames(res_CF2)<-NULL
  
  tmp_lobs<-c(1,grep("OEP",colnames(res_CF2)))
  tmp_lobs_AEP<-c(1,grep("AEP",colnames(res_CF2)))
  res_CF2_AEP <- res_CF2[,tmp_lobs_AEP]
  res_CF2<-res_CF2[,tmp_lobs]
  colnames(res_CF2_AEP)<-c("RP",Lobs)
  colnames(res_CF2)<-c("RP",Lobs)
  
  # Filling modelled information
  for (lob in Scenarios_RP$LoB){
    
    tmp_scen_RP<-as.numeric(Scenarios_RP[which(Scenarios_RP$LoB==lob),"RP1"])
    if(floor(tmp_scen_RP)==tmp_scen_RP) {
      Scenarios_RP[lob,"Mod_Loss_RP1"]<-res_CF2[tmp_scen_RP,lob]/1e6
    } else {
      Scenarios_RP[lob,"Mod_Loss_RP1"]<-(ceiling(tmp_scen_RP)-tmp_scen_RP)*res_CF2[floor(tmp_scen_RP),lob]/1e6 + (tmp_scen_RP-floor(tmp_scen_RP))*res_CF2[ceiling(tmp_scen_RP),lob]/1e6
    }
    tmp_scen_RP<-as.numeric(Scenarios_RP[which(Scenarios_RP$LoB==lob),"RP2"])
    if(floor(tmp_scen_RP)==tmp_scen_RP) {
      Scenarios_RP[lob,"Mod_Loss_RP2"]<-res_CF2[tmp_scen_RP,lob]/1e6
    } else {
      Scenarios_RP[lob,"Mod_Loss_RP2"]<-(ceiling(tmp_scen_RP)-tmp_scen_RP)*res_CF2[floor(tmp_scen_RP),lob]/1e6 + (tmp_scen_RP-floor(tmp_scen_RP))*res_CF2[ceiling(tmp_scen_RP),lob]/1e6
    }
    tmp_scen_RP<-as.numeric(Scenarios_RP[which(Scenarios_RP$LoB==lob),"RP_Criterion"])
    if(floor(tmp_scen_RP)==tmp_scen_RP) {
      Scenarios_RP[lob,"Mod_Loss_RP_Criterion"]<-res_CF2[tmp_scen_RP,lob]/1e6
    } else {
      Scenarios_RP[lob,"Mod_Loss_RP_Criterion"]<-(ceiling(tmp_scen_RP)-tmp_scen_RP)*res_CF2[floor(tmp_scen_RP),lob]/1e6 + (tmp_scen_RP-floor(tmp_scen_RP))*res_CF2[ceiling(tmp_scen_RP),lob]/1e6
    }
  }
  
  #For AoC : new folders for outputs
  dir_target<-paste(global_output,paste0("/Outputs/3.Reporting/Supp_", id_run, "/", run, " - Supp procedure/"),sep="")
  dir.create(dir_target,recursive = T)
  dir_target_reporting<-c(dir_target_reporting,dir_target)
  write.csv(as.data.frame(Scenarios_RP), file =paste(dir_target,paste(paste("Ren",I.Main$Target.year,sep=""),I.Main$Entity.name,I.Main$SubEntity,I.Main$MM_name,I.Main$Currency,I.Main$Zone,"Suppl_OEP_conv_checks",sep="_"),".csv",sep=""), row.names=FALSE)
  write.csv(res_CF2_AEP, file =paste(dir_target,paste(paste("Ren",I.Main$Target.year,sep=""),I.Main$Entity.name,I.Main$SubEntity,I.Main$MM_name,I.Main$Currency,I.Main$Zone,"Suppl_AEP_by_LoBs",sep="_"),".csv",sep=""), row.names=FALSE)
  write.csv(res_CF2, file =paste(dir_target,paste(paste("Ren",I.Main$Target.year,sep=""),I.Main$Entity.name,I.Main$SubEntity,I.Main$MM_name,I.Main$Currency,I.Main$Zone,"Suppl_OEP_by_LoBs",sep="_"),".csv",sep=""), row.names=FALSE)
  
  
  colnames(yearly_sim)[which(tolower(colnames(yearly_sim))=="year")]="YEAR"
  yearly_complete[[run]]<-yearly_sim
  Scenarios_RP <<- Scenarios_RP
}

yearly_complete <<- yearly_complete
I.Frequency <<- I.Frequency
O.Frequency <<- O.Frequency
I.Severity <<- I.Severity
I.Frequency <<- I.Frequency

rm(YELT_no_attacks,YELT_pos,yearly_sim)	
gc()

print("Model supplementation step completed...")



