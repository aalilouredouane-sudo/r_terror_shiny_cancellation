
print("-----------------------Running exposure visualisation-----------------------")

dir.create(paste0(global_output,"/Exposure_maps"))

mapping_LOBS <- Clymene_referential$LOB
tmp_indice_lob <- mapping_LOBS[match(PTF$SITE$LobTypeId,mapping_LOBS$ID),5]
PTF$SITE <- PTF$SITE[unlist(tmp_indice_lob),]
rm(tmp_indice_lob)


# Multisite non-degrouped policies are modified within PTF$SITE at this stage 
PTF$SITE[MULTISITE==TRUE,c("Longitude","Latitude"):=list(NA,NA)]

# Sites with unfit geocoding resolution are modified from PTF$SITE at this stage 
PTF$SITE<-PTF$SITE[GEOCODING==TRUE,]

# cleans variables that are not further usefull, restrict to sites that will be modelled only
PTF$SITE[,c("GEOCODING","RESOLUTION","MULTISITE","Country","Occupancy","Client_name"):=NULL]
PTF<-restrict_exposure(PTF,PTF,with_Id=TRUE)
PTF$SITE <- PTF$SITE[(!(is.na(Latitude)))&(!(is.na(Longitude)))]

for(tmp_area in names(AREA)){
  
  print(paste0("Generating ",tmp_area," exposure map"))
  
  tmp_map  <- AREA[[tmp_area]]
  tmp_map <- tmp_map[,.(LON,LAT)]
  tmp_map$value <- 1
  #empty_rast <- raster(xmn=min(tmp_map$LON),xmx=max(tmp_map$LON),ymn=min(tmp_map$LAT),ymx=max(tmp_map$LAT))
  #tmp_rast <- rasterize(tmp_map[,.(LON,LAT)],empty_rast,tmp_map$value)
  coordinates(tmp_map) <- ~LON+LAT
  projection(tmp_map) <- "+proj=longlat +datum=WGS84 +no_defs"
  
  tmp_rast <- rasterFromXYZ(tmp_map)
  projection(tmp_rast) <- "+proj=longlat +datum=WGS84 +no_defs"
  
  values(tmp_rast) <-1:length(tmp_rast)
  tmp_sites <- PTF$SITE[,.(Longitude,Latitude,NIV)]
  tmp_sites$sites_positions <- extract(tmp_rast,coordinates(tmp_sites[,.(Longitude,Latitude)]))
  tmp_sites <- tmp_sites[sites_positions!=0 & !is.na(sites_positions)]
  NIV_by_cell <- tmp_sites%>%
                  group_by(sites_positions)%>%
                  summarise(total_NIV=sum(NIV))%>%
                  as.data.table()
  
  cells_wo_expo <- setdiff(1:length(tmp_rast),NIV_by_cell$sites_positions)
  values(tmp_rast)[match(NIV_by_cell$sites_positions,values(tmp_rast))] <- NIV_by_cell$total_NIV
  values(tmp_rast)[cells_wo_expo] <- 0
  
  NIV_values <- unique(values(tmp_rast))
  NIV_values <- NIV_values[NIV_values!=0]
  
  col <- colorQuantile("YlOrRd",domain =NIV_values,n=9,probs =c(0,0.1,0.3,0.5,0.7,0.9,0.95,0.98,0.99,1) )
  
  qpal_colors <- unique(col(sort(NIV_values))) # hex codes
  qpal_labs <- quantile(NIV_values, c(0,0.1,0.3,0.5,0.7,0.9,0.95,0.98,0.99,1)) # depends on n from pal
  qpal_labs <- formatC(qpal_labs, format = "G", digits = 2)
  qpal_labs <- paste(qpal_labs[1:(length(qpal_labs)-1)], qpal_labs[-1], sep = " - ")
  
  leaf <- leaflet()%>%addTiles()%>%
    addRasterImage(tmp_rast,opacity = 0.4,colors = col)%>%
    addLegend(colors = qpal_colors, labels = qpal_labs, opacity = 0.4,title = "NIV Portfolio")%>%
    addCircleMarkers(lng=tmp_map$LON,lat=tmp_map$LAT,radius = 0.0000001,color = 'black',weight = 0.3,opacity = 10)
  
  
  saveWidget(leaf,file=paste0(global_output,"/Exposure_maps/",tmp_area,".html"))
  
  
}

rm(tmp_map,tmp_rast,NIV_values)
gc()

