
print("-----------------------Running weighted maps visualisation-----------------------")


cities_referential <- fread("www/Referentiel_villes_osm.csv")

if(weight_referential==""){
  
  weight_referential<-"www/WEIGHTS_DISTRIBUTION.xlsx"
  
}else{
  #dir.create(paste0("%OutputFolder%","/Inputs/"),showWarnings=FALSE,recursive=TRUE)
  file.copy(from=weight_referential,to=paste0(global_output,"/Inputs/",basename(weight_referential)),recursive=FALSE)
  
}

weight_referential <-  read_all_sheets(weight_referential)
weight_referential$CLASSES_mapping$class <- str_replace_all(weight_referential$CLASSES_mapping$class,pattern = " ",replacement = ".")
weights_classes <- weight_referential$CLASSES_mapping$class

dir.create(paste0(global_output,"/","weighted_maps_visu"))

area_weights_methods <- as.list(rep("entity_weights",length(AREA)))
names(area_weights_methods) <- names(AREA)
  
  
  for(tmp_city_name in names(AREA)){
    
    print(paste0("Generating ",tmp_city_name))
    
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
      
         
      if(area_weights_methods[[tmp_city_name]]=="entity_weights"){
        
        tmp_area <- tmp_area[,.(LON,LAT,WEIGHT)]
        
        coordinates(tmp_area) <- ~LON+LAT
        projection(tmp_area) <- "+proj=longlat +datum=WGS84 +no_defs"
        
        tmp_rast <- rasterFromXYZ(tmp_area)
        projection(tmp_rast) <- "+proj=longlat +datum=WGS84 +no_defs"
        
        weight_values <- unique(values(tmp_rast))
        weight_values <- weight_values[weight_values!=0 & !(is.na(weight_values))]
        
        col <- colorQuantile("YlOrRd",domain =weight_values,n=min(length(weight_values),9))
        
        qpal_colors <- unique(col(sort(weight_values))) # hex codes
        qpal_labs <- quantile(weight_values,  seq(0,1,length.out = min(length(weight_values),9)+1)) # depends on n from pal
        qpal_labs <- formatC(qpal_labs, format = "G", digits = 2)
        qpal_labs <- paste(qpal_labs[1:(length(qpal_labs)-1)], qpal_labs[-1], sep = " - ")
        
        leaf <- leaflet()%>%addTiles()%>%addRasterImage(tmp_rast,opacity = 0.6,colors = col)%>%addLegend(colors = qpal_colors, labels = qpal_labs, opacity = 1)
        
        saveWidget(leaf,file=paste0(global_output,"/weighted_maps_visu/",tmp_city_name,"_all_TNTs.html"))
        
        
        
      }else{
        
        for(tmp_weight_class in weights_classes){
          
          to_keep <- c("LON","LAT",tmp_weight_class)
          tmp_area_weight <- tmp_area[,..to_keep]
          
          coordinates(tmp_area_weight) <- ~LON+LAT
          projection(tmp_area_weight) <- "+proj=longlat +datum=WGS84 +no_defs"
          
          tmp_rast <- rasterFromXYZ(tmp_area_weight)
          projection(tmp_rast) <- "+proj=longlat +datum=WGS84 +no_defs"
          
          weight_values <- unique(values(tmp_rast))
          weight_values <- weight_values[weight_values!=0 & !(is.na(weight_values))]
          
          col <- colorQuantile("YlOrRd",domain =weight_values,n=min(length(weight_values),9))
          
          qpal_colors <- unique(col(sort(weight_values))) # hex codes
          qpal_labs <- quantile(weight_values,  seq(0,1,length.out = min(length(weight_values),9)+1)) # depends on n from pal
          qpal_labs <- formatC(qpal_labs, format = "G", digits = 2)
          qpal_labs <- paste(qpal_labs[1:(length(qpal_labs)-1)], qpal_labs[-1], sep = " - ")
          
          leaf <- leaflet()%>%addTiles()%>%addRasterImage(tmp_rast,opacity = 0.6,colors = col)%>%addLegend(colors = qpal_colors, labels = qpal_labs, opacity = 1)
          
          saveWidget(leaf,file=paste0(global_output,"/weighted_maps_visu/",tmp_city_name,"_",tmp_weight_class,".html"))
          
          
  
        }
        
        
      }
      
    }
    
    #fwrite(Stoch_loss_tables[[tmp_city_name]],file=paste0("%OutputFolder%","/Inputs/Weighted_ELTs/",tmp_city_name,".csv"))
    
  }
  
  
  

