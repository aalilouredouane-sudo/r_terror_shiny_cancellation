
print("-----------------------Running TNT cost visualisation-----------------------")


dir.create(paste0(global_output,"/TNT_cost_maps"))

for(tmp_area in names(Stoch_loss_tables)){
  
  
  tmp_map  <- Stoch_loss_tables[[tmp_area]]
  tmp_LoBs <- setdiff(colnames(tmp_map),c("LAT","LON","TNT","WEIGHT","PROFILE",metric_names,metric_names_old))
  TNT_list <- unique(tmp_map$TNT)
  TNT_list <- sort(TNT_list[TNT_list!=0])
  TNT_visu <- TNT_list[seq(1,length(TNT_list),by=2)+ifelse(length(TNT_list)%%2==0,1,0)]
  
  for(tmp_TNT in TNT_visu){
    
    print(paste0("Generating ",tmp_area," ",tmp_TNT," kg map"))
    
    tmp_map_TNT <- tmp_map[TNT==tmp_TNT,]
    tmp_map_TNT[,total_loss:=apply(.SD,1,sum),.SDcols=tmp_LoBs]
    tmp_map_TNT <- tmp_map_TNT[,.(LON,LAT,total_loss)]
    
    coordinates(tmp_map_TNT) <- ~LON+LAT
    projection(tmp_map_TNT) <- "+proj=longlat +datum=WGS84 +no_defs"
    
    tmp_rast <- rasterFromXYZ(tmp_map_TNT)
    projection(tmp_rast) <- "+proj=longlat +datum=WGS84 +no_defs"
    values(tmp_rast)[is.na(values(tmp_rast))] <- 0
  
    NIV_values <- unique(values(tmp_rast))
    #NIV_values <- NIV_values[NIV_values!=0]
    
    col <- colorQuantile("YlOrRd",domain =NIV_values,n=9,probs = c(0,0.1,0.3,0.5,0.7,0.9,0.95,0.98,0.99,1))
    
    #qpal_colors <- unique(col(sort(NIV_values))) # hex codes
    #qpal_labs <- quantile(NIV_values, c(0,0.1,0.3,0.5,0.7,0.9,0.925,0.95,0.975,1)) # depends on n from pal
    qpal_labs <- quantile(NIV_values, c(0,0.1,0.3,0.5,0.7,0.9,0.95,0.98,0.99,1)) # depends on n from pal
    qpal_labs <- formatC(qpal_labs, format = "G", digits = 2)
    qpal_labs <- paste(qpal_labs[-length(qpal_labs)], qpal_labs[-1], sep = " - ")
    
    leaf <- leaflet()%>%addTiles()%>%addRasterImage(tmp_rast,opacity = 0.6,colors = col)%>%addLegend(pal = col, values = NIV_values, labels = qpal_labs, title = "NIV percentiles", opacity = 1)
    
    saveWidget(leaf,file=paste0(global_output,"/TNT_cost_maps/",tmp_area,"_",tmp_TNT,"kg",".html"))
    
    
  }
  

}

rm(tmp_map,tmp_rast,NIV_values)
gc()

