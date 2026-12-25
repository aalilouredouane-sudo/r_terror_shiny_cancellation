#--------------------------------------------ELT read and retreatment------------------------------


  elt_list<-list.files(path=ELT_data_path,".csv",full.names=TRUE)

  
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
     
     if ("WEIGHT" %!in% colnames(l)){
       l[,WEIGHT:=1]
     }
     
     if ("PROFILE" %!in% colnames(l)){           
       l[,PROFILE:="Neutral"]
     }
     
     return(l);
   })
   

   link_area <- "/Inputs/ELTs"
   path_area <- paste0(global_output,link_area)
   dir.create(path_area,showWarnings=FALSE,recursive=TRUE)
   
   # area
   file.copy(from = ELT_data_path, to = path_area, recursive=TRUE)  

# # For AOC : adding the AREA creation for AoC steps
