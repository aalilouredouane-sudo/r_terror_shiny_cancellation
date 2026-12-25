

############################
#   0 - Define functions   #
############################


# read all sheet of an excel file and store their content in a list
read_all_sheets = function(xlsxFile, sheet_names=NULL,...){
  
  if (is.null(sheet_names)){
    sheet_names = openxlsx::getSheetNames(xlsxFile)
  }else{
    sheet_names<-intersect(sheet_names,openxlsx::getSheetNames(xlsxFile))
  }
  sheet_list = as.list(rep(NA, length(sheet_names)))
  names(sheet_list) = sheet_names
  for (sn in sheet_names) {
    sheet_list[[sn]] = data.table(openxlsx::read.xlsx(xlsxFile, sheet=sn, ...))
  }
  return(sheet_list)
}

set_colclass <- function(res,tmp_class){
  stopifnot(all(tmp_class %in% c("integer", "numeric","character","logical")))
  
  set_type<-function(k){
    switch(i,
           "character"=as.character(k),
           "numeric"=as.numeric(k),
           "integer"=as.integer(k),
           "logical"=as.logical(k))
  }
  
  for(i in unique(tmp_class, names(res))){
    for (col_name in colnames(res)[tmp_class==i]){
      set(res,j=col_name,value=set_type(res[[col_name]]))
    }	
  }
  
}

####################################
#   0.3 - Define peril functions   #
####################################

perils_parents <- function(x) {
  r <- x
  if (any(c("WS", "SS") %in% r)) {
    r <- c(r, "WSS")
  }
  if (any(c("SL", "FF", "GS") %in% r)) {
    r <- c(r, "EQ")
  }
  if (any(c( "FP") %in% r)) {
    r <- c(r, "FP")
  }
  # NEW FI for MEXICO
  if (any(c( "FI") %in% r)) {
    r <- c(r, "FI")
  }
  # NEW FI for MEXICO
  if (any(c("WSS", "EQ", "FL", "TH", "SU", "TE", "FP", "RI", "WF","CF","FZ","DG", "FI") %in% r)) {
    r <- c(r, "ALL")
  }
  return(unique(r[!r %in% x]))
}

ajout_perils_parents <- function(x) {
  r <- c(x, perils_parents(x))
  return(unique(r))
}

perils_enfants <- function(x) {
  r <- x
  if ("ALL" %in% r) {
    r <- c(r, "WSS", "EQ", "FL", "TH", "SU", "TE", "RI", "WF","CF","FZ","DG","FP")
  }
  if ("EQ" %in% r) {
    r <- c(r, "GS", "FF", "SL")
  }
  if ("WSS" %in% r) {
    r <- c(r, "WS", "SS")
  }
  if ("CF" %in% r) {
    r <- c(r,"CF")
  }
  if ("FP" %in% r) {
    r <- c(r, "FP")
  }
  # NEW FI for MEXICO
  if ("FI" %in% r) {
    r <- c(r, "FI")
  }
  return(unique(r[!r %in% x]))
}

ajout_perils_enfants <- function(x) {
  r <- c(x, perils_enfants(x))
  return(unique(r))
}

nomenclature_peril <- function(x) {
  nom <- rep(0,length(x))
  #ALL
  nom[which(x == "ALL")] <- 1
  #WINDSTORM_WITH_STORM_SURGE
  nom[which(x == "WINDSTORM_WITH_STORM_SURGE" | x == "WSS")] <- 2
  #WINDSTORM_ONLY
  nom[which(x == "WINDSTORM_ONLY" | x == "WS")] <- 3
  #STORM_SURGE
  nom[which(x == "STORM_SURGE" | x == "SS")] <- 4
  #EARTHQUAKE
  nom[which(x == "EARTHQUAKE" | x == "EQ")] <- 5
  #GROUND_SHAKING
  nom[which(x == "GROUND_SHAKING" | x == "GS")] <- 6
  #FIRE_FOLLOWING
  nom[which(x == "FIRE_FOLLOWING" | x == "FF")] <- 7
  #SPRINKLER_LEAKAGE
  nom[which(x == "SPRINKLER_LEAKAGE" | x == "SL")] <- 8
  #FLOOD"
  nom[which(x == "FLOOD" | x == "FL")] <- 9
  #"TORNADO_HAIL
  nom[which(x == "TORNADO_HAIL" | x == "TH")] <- 10
  #SUBSIDENCE
  nom[which(x == "SUBSIDENCE" | x == "SU")] <- 11
  #TERRORISM
  nom[which(x == "TERRORISM" | x == "TE")] <- 12
  #"RIOT
  nom[which(x == "RIOT" | x == "RI")] <- 13
  #CONFLAGRATION
  nom[which(x == "CONFLAGRATION" | x == "CF")] <- 14
  #FREEZE
  nom[which(x == "FREEZE" | x == "FZ")] <- 15
  #DROUGHT
  nom[which(x == "DROUGHT" | x == "DG")] <- 17
  #WILDFIRE
  nom[which(x == "WILDFIRE" | x == "WF")] <- 17
  #FIRE_PROPERTY
  nom[which(x == "FIRE_PROPERTY" | x == "FP")] <- 18
  #FIRE
  nom[which(x == "FIRE" | x == "FI")] <- 19
  
  return(unique(nom))
}


