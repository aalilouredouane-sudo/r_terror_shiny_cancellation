# initialize R workspace

valid_run_options<<-TRUE
run_selected<<-TRUE
options(max.print = 1000)
options(datatable.integer64="character")
metric_names<<-c("NIV_AXA","NIV_200","NIV_1000") 
metric_names_old<<-c("TIV","NIV","NIV_100","RISKS","RADIUS")
dec_sep<<-"."
catfile_target_size<<-50000

# "not in" function
'%!in%' <<- function(x,y)!('%in%'(x,y))

# return current R variables size in RAM
list_obj_sizes <<- function(list_obj=ls(envir=.GlobalEnv, all.names=TRUE),N_elements=NULL){ 
  sizes <- sapply(list_obj, function(n) object.size(get(n)), simplify = FALSE) 
  if (is.null(N_elements)){
    sizes<-sizes[order(-sapply(sizes,ceiling))]
  }else{
    sizes<-sizes[order(-sapply(sizes,ceiling))][intersect(c(1:N_elements),c(1:length(sizes)))]
  }
  
  print(sapply(sizes, function(s) format(s, unit = 'auto'))) 	
} 


# force data table column class to pre-defined types
set_colclass <<- function(res,tmp_class){
  stopifnot(all(tmp_class %in% c("integer", "numeric","character","logical")))
  
  for(i in unique(tmp_class)){
    for (col_name in colnames(res)[tmp_class==i]){
      
      print(i)
      print(col_name)
      
      switch(i,	"character"=res[,(col_name):=lapply(.SD,"as.character"),.SDcols=col_name],
             "numeric"=res[,(col_name):=lapply(.SD,"as.numeric"),.SDcols=col_name],
             "integer"=res[,(col_name):=lapply(.SD,"as.integer"),.SDcols=col_name],
             "logical"=res[,(col_name):=lapply(.SD,"as.logical"),.SDcols=col_name])
    }	
  }
  
}


# Vérifie la bonne installation des packages.Installe dans le cas contraire.
# @param p le package a testé
usePackage <<- function(p) {
  if (!is.element(p, installed.packages()[,1]))
    install.packages(p, dep = TRUE, repos='http://cran.us.r-project.org')
  require(p, character.only = TRUE)
}


#_____________________________________________Summary_of_Input_parameters.addNew__________________
# Description:	Summarize in  a data frame all the input parameters
#________________________________________________________________________________________________
Summary_of_Input_parameters.addNew <<- function(Summary_of_Input_parameters, parameter, value){
  result = Summary_of_Input_parameters
  for (i in 1:length(parameter)){
    size = length(result$PARAMETER)
    result$PARAMETER[size+1] = parameter[i]
    result$VALUE[size+1] = value[i]
  }
  return(result)
}



##########################
# Severity : blast tonnage distribution
##########################


# CDF for tonnage severity
p_sev<<-function(x,sev){  
  #les x qui suivent une loi unif
  l1_list<-(x<=sev[2,"sev_param2"])
  
  #Les x supérieur au seuil uniforme => GPD
  l2_list<-(x>sev[2,"sev_param2"])
  
  #x supérieur au cap de 10 tonnes
  l3_list<-(x>=sev[2,"b1"])
  
  
  #F.d.r uniforme pondérée par la taille 
  psev1<-punif(x[l1_list],sev[1,"sev_param1"],sev[1,"sev_param2"])*sev[1,"size"]
  
  #On part de la proportion uniforme
  psev2<-sev[1,"size"]+evir::pgpd(x[l2_list],sev[2,"sev_param1"],sev[2,"sev_param2"], sev[2,"sev_param3"])*sev[2,"size"]
  
  x[l1_list]<-psev1
  x[l2_list]<-psev2
  x[l3_list]<-1
  
  return(x)
  
}

# ICDF for tonnage severity 
q_sev<<-function(q,sev){
  q1<-(q<=sev[1,"size"])
  q2<-(q>sev[1,"size"])
  
  qsev1<-qunif(q[q1]/sev[1,"size"],sev[1,"sev_param1"],sev[1,"sev_param2"])
  qsev2<-pmin(evir::qgpd((q[q2]-sev[1,"size"])/sev[2,"size"], sev[2,"sev_param1"], sev[2,"sev_param2"], sev[2,"sev_param3"]),sev[2,"b1"])
  
  q[q1]<-qsev1
  q[q2]<-qsev2
  
  return(q)
  
} 


# Random PDF for tonnage severity  
r_sev<<-function(n,sev){
  p<-runif(n)  
  
  #Inversion de la fonction de répartition
  #on retourne les petits tonnages (uniformes) et les tonnages de la GPD.
  return(q_sev(p,sev))
  
}


#Fonction OEP(Occurrence Exceeding Probalility)
OEP_<<-function(freq,sev,x){  
  if (length(freq)>1){
    
    tmp<-p_sev(x,sev)
    res<-(1-(freq[2]/(1-(1-freq[2])*tmp))^freq[1]) # OEP cas freq NB
    return(res)
    
  }else{
    
    tmp<-p_sev(x,sev)
    res<-(1-exp(-freq*(1-tmp)))  # OEP cas freq Poisson
    return(res)
    
  }
}


#Fonction niveau de retour :c'est l'inverse généralisée du la période de retour (expression du tonnage en fonction de la période de retour)
OEP_inv_<<-function(freq,sev,q_oep){
  if (length(freq)>1){
    
    q<-(1-freq[2]/(1-q_oep)^(1/freq[1]))/(1-freq[2]) #  cas freq NB
    X<-q_sev(q,sev) 
    return(X)
    
  }else{
    
    q<-1+log(1-q_oep)/freq #  cas freq Poisson
    X<-q_sev(q,sev)  
    return(X)
    
  }
}

##################
# Générateur fréquence.
##################

# parametrize NB through MME estimators
fit.MME.nbinom <<- function(mu,s2)
{
  p <- mu/s2;
  r <- mu*p/(1-p);
  return(c(r = r, p = p));
}

# Fonction quantile fréquence
q_freq <<- function(q, freq) {
  x <- if (freq[2]==0){
    qnorm(q, as.numeric(freq[1]),0)
  }else{ 
    if (freq[1]>=freq[2]) {
      qpois(q, freq[1])
    }else{
      qnbinom(q, as.numeric(freq[1]^2/(freq[2]*(1-freq[1]/freq[2]))), as.numeric(freq[1]/freq[2]))
    }
  }
  return(x)
}

# Fonction de répartition fréquence
p_freq <<- function(x, freq) {
  p <- if (freq[2]==0){
    pnorm(x, as.numeric(freq[1]),0)
  }else{
    if (freq[1]>=freq[2]) {
      ppois(x, as.numeric(freq[1]))
    }else{
      pnbinom(x, as.numeric(freq[1]^2/(freq[2]*(1-freq[1]/freq[2]))), as.numeric(freq[1]/freq[2]))
    }
  }
  return(p)
}

# fonction aléatoire
r_freq <<- function(n, freq) {
  x <<-if(freq[2]==0){
    rnorm(n,as.numeric(freq[1]),0)
  }else{
    if (freq[1]>=freq[2]) {
      rpois(n, as.numeric(freq[1]))
    }else{
      rnbinom(n, as.numeric(freq[1]^2/(freq[2]*(1-freq[1]/freq[2]))), as.numeric(freq[1]/freq[2]))
    }
  }
  return(x)
}


