
print("-----------------------Running TNT cost visualisation for industrial sites-----------------------")



tmp_map  <- Stoch_loss_tables[[1]]
TNT_list <- unique(tmp_map$TNT)
TNT_list <- sort(TNT_list[TNT_list!=0])
TNT_visu <- TNT_list[seq(1,length(TNT_list),by=2)+ifelse(length(TNT_list)%%2==0,1,0)]
link_ELT_indus <- "/Industrial_ELTs_cost_maps/"
dir.create(paste0(global_output,link_ELT_indus))


for(tmp_TNT in TNT_visu){
  
  print(paste0("Generating map for TNT : ",tmp_TNT))
  
  summary_table <- data.frame(area_names=names(Stoch_loss_tables),max_loss=0,LAT=0,LON=0)
  
  for(tmp_area in names(Stoch_loss_tables)){
    
    tmp_map  <- Stoch_loss_tables[[tmp_area]]
    tmp_LoBs <- setdiff(colnames(tmp_map),c("LAT","LON","TNT","WEIGHT","PROFILE",metric_names,metric_names_old))
    
    tmp_map_TNT <- tmp_map[TNT==tmp_TNT,]
    tmp_map_TNT[,total_loss:=apply(.SD,1,sum),.SDcols=tmp_LoBs]
    tmp_map_TNT <- tmp_map_TNT[,.(LON,LAT,total_loss)]
    tmp_max_loss <- max(tmp_map_TNT$total_loss)
    tmp_map_TNT <- tmp_map_TNT[total_loss==tmp_max_loss,]
    
    if(nrow(tmp_map_TNT)>1){ #If several 0 
      
      tmp_map_TNT <- tmp_map_TNT[1,]
    }
    
    
    summary_table[summary_table$area_names==tmp_area,c("max_loss","LAT","LON")] <- c(tmp_map_TNT$total_loss,tmp_map_TNT$LAT,tmp_map_TNT$LON)
    
    
  }
  
  summary_table <- summary_table[order(summary_table$max_loss,decreasing=T),]
  
  summary_table$max_loss <- summary_table$max_loss/1e6
  
  summary_table_top_10 <- summary_table[1:min(nrow(summary_table),10),]
  
  #Then we create the parameters of the map, radius of the circle and colors
  
  pal_cost <- colorBin(
    palette = brewer.pal(9,"OrRd")[-c(1:2)], #define a palette without the 2 lightest colors
    domain = summary_table$max_loss)  
  
  Rmax <- 5000 # define Radius limits for circles
  Rmin <- 500
  
  a_cost <- (Rmax-Rmin)/(max(summary_table$max_loss)-min(summary_table$max_loss))
  b_cost <- Rmax-a_cost*max(summary_table$max_loss)
  
  
  map_cost <- leaflet() %>% 
    addProviderTiles("CartoDB.Positron") %>% 
    addCircles(data=summary_table, radius=~(a_cost*max_loss+b_cost), color = ~pal_cost(max_loss), label=paste(summary_table$area_names,":",round(summary_table$max_loss,1))) %>%
    addLegend(title = paste0("Total cost for ", tmp_TNT ," TNT equiv, in Million units"), pal=pal_cost, values=summary_table$max_loss)
  
  map_cost_top_10 <- leaflet() %>% 
    addProviderTiles("CartoDB.Positron") %>% 
    addCircles(data=summary_table_top_10, radius=~(a_cost*max_loss+b_cost), color = ~pal_cost(max_loss), label=paste(summary_table_top_10$area_names,":",round(summary_table_top_10$max_loss,1))) %>%
    addLegend(title = paste0("Total cost for ", tmp_TNT ," TNT equiv, in Million units"), pal=pal_cost, values=summary_table$max_loss)
  
  
  
  
  saveWidget(map_cost,file=paste0(global_output,link_ELT_indus,"TNT_",tmp_TNT,"_all_sites.html"))
  saveWidget(map_cost_top_10,file=paste0(global_output,link_ELT_indus,"TNT_",tmp_TNT,"_top10_sites.html"))
  fwrite(summary_table,file = paste0(global_output,link_ELT_indus,"summary_table_all_sites.csv"))

}


